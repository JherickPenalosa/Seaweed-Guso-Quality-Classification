import '../common/skeleton_box.dart';

import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../models/selected_image.dart';
import '../common/loading_state.dart';
import '../common/error_message.dart';
import 'analyzing_overlay.dart';

class ImageUploadArea extends StatefulWidget {
  final ValueChanged<SelectedImage?> onImageChanged;
  final bool isAnalyzing;
  final SelectedImage? image;
  final bool isSaving;
  final ValueChanged<bool>? onPickingChanged;
  final Future<FilePickerResult?> Function()? pickFiles;

  const ImageUploadArea({
    super.key,
    required this.onImageChanged,
    required this.image,
    required this.isSaving,
    this.isAnalyzing = false,
    this.onPickingChanged,
    this.pickFiles,
  });

  @override
  State<ImageUploadArea> createState() => _ImageUploadAreaState();
}

class _ImageUploadAreaState extends State<ImageUploadArea> {
  bool _picking = false;
  String? _error;
  bool get _busy => _picking || widget.isAnalyzing || widget.isSaving;

  @override
  void didUpdateWidget(ImageUploadArea oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.image != widget.image || widget.isAnalyzing) _error = null;
  }

  Future<void> _pickImage() async {
    if (_busy) return;
    setState(() {
      _picking = true;
      _error = null;
    });
    widget.onPickingChanged?.call(true);
    SelectedImage? next;
    String? error;
    try {
      final result =
          await (widget.pickFiles?.call() ??
              FilePicker.platform.pickFiles(
                type: FileType.custom,
                allowedExtensions: ['png', 'jpg', 'jpeg'],
                withData: true,
              ));
      if (!mounted || result == null || result.files.isEmpty) return;
      final file = result.files.first;
      final bytes = file.bytes;
      if (bytes == null || bytes.isEmpty) {
        error = 'This file is empty or unreadable. Choose another photo.';
        return;
      }
      final photo = SelectedImage(fileName: file.name, bytes: bytes);
      if (!photo.isSupportedFormat) {
        error = 'Choose a PNG, JPG or JPEG photo.';
        return;
      }
      // Decode a thumbnail before replacing a previous photo or report.
      final codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: 64,
        allowUpscaling: false,
      );
      try {
        final frame = await codec.getNextFrame();
        frame.image.dispose();
      } finally {
        codec.dispose();
      }
      next = photo;
    } catch (_) {
      error = 'Could not open this photo. Try another PNG or JPEG file.';
    } finally {
      if (mounted) {
        setState(() {
          _picking = false;
          _error = error;
        });
        widget.onPickingChanged?.call(false);
      }
    }
    if (mounted && next != null) widget.onImageChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _content(context),
        if (_error != null) ...[
          const SizedBox(height: 12),
          ErrorMessage(
            message: _error!,
            onDismiss: () => setState(() => _error = null),
          ),
        ],
      ],
    );
  }

  Widget _content(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final selected = widget.image;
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
          onTap: _busy ? null : _pickImage,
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
                  if (_picking)
                    const LoadingState(
                      compact: true,
                      title: 'Selecting photo...',
                    )
                  else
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
          onPressed: _busy ? null : _pickImage,
          icon: _picking
              ? const BusyIcon()
              : const Icon(Icons.swap_horiz, size: 18),
          label: Text(_picking ? 'Selecting photo...' : 'Change'),
        ),
        TextButton.icon(
          onPressed: _busy ? null : () => widget.onImageChanged(null),
          icon: const Icon(Icons.close, size: 18),
          label: const Text('Remove'),
        ),
      ],
    );

    return Column(
      children: [
        AnalyzingOverlay(
          isAnalyzing: widget.isAnalyzing,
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
              frameBuilder: skeletonImageFrame,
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
