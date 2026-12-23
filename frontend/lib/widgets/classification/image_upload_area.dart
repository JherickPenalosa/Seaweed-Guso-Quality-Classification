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
    final colors = Theme.of(context).colorScheme;
    final selected = image;
    if (selected == null) {
      return Material(
        color: colors.isLight ? colors.surface : colors.inset,
        elevation: colors.isLight ? 4 : 0,
        shadowColor: colors.isLight ? const Color(0x40124D30) : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
          side: BorderSide(color: colors.primary.withValues(alpha: .5)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _busy ? null : () => _pickImage(context),
          hoverColor: colors.isLight
              ? colors.primary.withValues(alpha: .06)
              : const Color(0x117BDF50),
          focusColor: colors.isLight
              ? colors.primary.withValues(alpha: .12)
              : const Color(0x227BDF50),
          child: SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 16),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: colors.isLight ? 30 : 26,
                    backgroundColor: colors.workspaceIcon,
                    child: Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 28,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Upload a guso photo',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: colors.heading,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'PNG, JPG or JPEG',
                    style: TextStyle(color: colors.description),
                  ),
                  const SizedBox(height: 18),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      child: Text(
                        'Choose image',
                        style: TextStyle(
                          color: colors.isLight
                              ? colors.onPrimary
                              : colors.canvas,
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
        Icon(Icons.image_outlined, size: 20, color: colors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Tooltip(
            message: selected.fileName,
            child: Text(
              selected.fileName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: colors.description),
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
              color: colors.inset,
              borderRadius: BorderRadius.circular(AppRadius.large),
              border: Border.all(
                color: colors.isLight
                    ? colors.panelBorder
                    : const Color(0x407BDF50),
              ),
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
