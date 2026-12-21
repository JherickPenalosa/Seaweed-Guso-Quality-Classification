import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../models/selected_image.dart';
import 'analyzing_overlay.dart';

class ImageUploadArea extends StatelessWidget {
  final ValueChanged<SelectedImage?> onImageChanged;
  final bool isAnalyzing;
  final SelectedImage? image;
  final bool isSaving;

  const ImageUploadArea({
    super.key,
    required this.onImageChanged,
    required this.image,
    required this.isSaving,
    this.isAnalyzing = false,
  });

  bool get _busy => isAnalyzing || isSaving;

  Future<void> _pickImage(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['png', 'jpg', 'jpeg'],
      withData: true,
    );

    if (result == null || result.files.isEmpty) {
      return;
    }

    final file = result.files.first;

    if (file.bytes == null) {
      return;
    }

    final selectedImage = SelectedImage(
      fileName: file.name,
      bytes: file.bytes!,
    );

    if (!selectedImage.isSupportedFormat) {
      return;
    }

    if (context.mounted) onImageChanged(selectedImage);
  }

  @override
  Widget build(BuildContext context) {
    final selected = image;
    if (selected == null) {
      return Material(
        color: AppColors.surfaceDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
          side: const BorderSide(color: Color(0x807BDF50)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _busy ? null : () => _pickImage(context),
          hoverColor: const Color(0x117BDF50),
          focusColor: const Color(0x227BDF50),
          child: SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 16),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.primaryDark,
                    child: Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 28,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Upload a guso photo',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'PNG, JPG or JPEG',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 18),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      child: Text(
                        'Choose image',
                        style: TextStyle(
                          color: AppColors.background,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final filename = Row(
      children: [
        const Icon(Icons.image_outlined, size: 20, color: AppColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Tooltip(
            message: selected.fileName,
            child: Text(
              selected.fileName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ),
      ],
    );
    final actions = Wrap(
      children: [
        TextButton.icon(
          onPressed: _busy ? null : () => _pickImage(context),
          icon: const Icon(Icons.swap_horiz, size: 18),
          label: const Text('Change'),
        ),
        TextButton.icon(
          onPressed: _busy ? null : () => onImageChanged(null),
          icon: const Icon(Icons.close, size: 18),
          label: const Text('Remove'),
        ),
      ],
    );

    return Column(
      children: [
        AnalyzingOverlay(
          isAnalyzing: isAnalyzing,
          child: Container(
            width: double.infinity,
            height: (MediaQuery.sizeOf(context).height * .42)
                .clamp(240.0, 420.0)
                .toDouble(),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.surfaceDark,
              borderRadius: BorderRadius.circular(AppRadius.large),
              border: Border.all(color: const Color(0x407BDF50)),
            ),
            child: Image.memory(
              selected.bytes,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              semanticLabel: 'Selected photo',
            ),
          ),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 440 ||
                MediaQuery.textScalerOf(context).scale(14) > 20) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [filename, actions],
              );
            }
            return Row(
              children: [
                Expanded(child: filename),
                actions,
              ],
            );
          },
        ),
      ],
    );
  }
}
