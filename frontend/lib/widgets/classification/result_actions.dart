import '../../app/theme.dart';

import 'package:flutter/material.dart';

/// Action buttons for a completed classification result.
///
/// The parent screen owns the actual save request and any confirmation
/// shown when the user chooses to discard an unsaved result.
class ResultActions extends StatelessWidget {
  final VoidCallback onUploadNext;
  final VoidCallback onSave;
  final bool isSaved;

  /// Set true while the parent screen is saving to PostgreSQL.
  final bool isSaving;
  final bool saveFailed;
  final String? saveError;

  /// Set true while the parent is otherwise busy (for example, analyzing).
  final bool isBusy;

  /// Set false for rejected images or results without a savable record.
  final bool canSaveResult;

  const ResultActions({
    super.key,
    required this.onUploadNext,
    required this.onSave,
    this.isSaved = false,
    this.isSaving = false,
    this.saveFailed = false,
    this.saveError,
    this.isBusy = false,
    required this.canSaveResult,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final canUploadNext = !isSaving && !isBusy;
    final canSave = !isSaved && !isSaving && !isBusy;

    if (!canSaveResult) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElevatedButton.icon(
            onPressed: canUploadNext ? onUploadNext : null,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: const Text('Upload another image'),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: null,
            icon: const Icon(Icons.block, size: 18),
            label: const Text('Save unavailable'),
          ),
        ],
      );
    }

    String statusText;
    IconData statusIcon;

    if (isSaving) {
      statusText = 'Saving classification to History...';
      statusIcon = Icons.sync_outlined;
    } else if (saveFailed) {
      statusText = saveError ?? 'Could not save to History. Please try again.';
      statusIcon = Icons.error_outline;
    } else if (isSaved) {
      statusText = 'Classification saved to History.';
      statusIcon = Icons.check_circle_outline;
    } else {
      statusText =
          'Not saved yet. Uploading another image may discard this result.';
      statusIcon = Icons.info_outline;
    }

    Widget uploadButton({required bool compact}) {
      return SizedBox(
        height: 56,
        child: OutlinedButton.icon(
          onPressed: canUploadNext ? onUploadNext : null,
          icon: const Icon(Icons.add_photo_alternate_outlined, size: 20),
          label: Text(compact ? 'Next image' : 'Upload next'),
        ),
      );
    }

    Widget saveButton() {
      return SizedBox(
        height: 56,
        child: ElevatedButton.icon(
          onPressed: canSave ? onSave : null,
          icon: isSaving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  isSaved ? Icons.check_circle_outline : Icons.save_outlined,
                  size: 20,
                ),
          label: Text(
            isSaving
                ? 'Saving...'
                : isSaved
                ? 'Saved'
                : saveFailed
                ? 'Retry save'
                : 'Save result',
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 520;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (compact)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  saveButton(),
                  const SizedBox(height: 12),
                  uploadButton(compact: true),
                ],
              )
            else
              Row(
                children: [
                  Expanded(child: uploadButton(compact: false)),
                  const SizedBox(width: 16),
                  Expanded(child: saveButton()),
                ],
              ),
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: Container(
                padding: saveFailed
                    ? const EdgeInsets.all(14)
                    : EdgeInsets.zero,
                decoration: saveFailed
                    ? BoxDecoration(
                        color: colors.isLight
                            ? colors.errorContainer
                            : const Color(0xFF381919),
                        borderRadius: BorderRadius.circular(12),
                      )
                    : null,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      statusIcon,
                      color: saveFailed
                          ? colors.isLight
                                ? colors.error
                                : const Color(0xFFFFB4AB)
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                      size: 17,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        statusText,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: saveFailed
                              ? colors.isLight
                                    ? colors.error
                                    : const Color(0xFFFFB4AB)
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: saveFailed ? 15 : 13,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
