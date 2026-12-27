import '../common/loading_state.dart';
import '../common/status_banner.dart';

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
          const Center(child: Text('Save unavailable')),
        ],
      );
    }

    final status = isSaving
        ? const StatusBanner(
            kind: StatusKind.info,
            message: 'Saving to History...',
          )
        : isSaved
        ? const StatusBanner(
            kind: StatusKind.success,
            message: 'Classification saved to History.',
          )
        : saveFailed
        ? StatusBanner(
            kind: StatusKind.error,
            title: 'Save not confirmed',
            message:
                saveError ?? 'Your result is still here. Try saving again.',
          )
        : const StatusBanner(
            kind: StatusKind.info,
            message: 'Save this assessment to History before choosing another photo.',
          );

    Widget uploadButton({required bool compact}) {
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: OutlinedButton.icon(
          onPressed: canUploadNext ? onUploadNext : null,
          icon: const Icon(Icons.add_photo_alternate_outlined, size: 20),
          label: Text(compact ? 'Next image' : 'Upload next'),
        ),
      );
    }

    Widget saveButton() {
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: ElevatedButton.icon(
          onPressed: canSave ? onSave : null,
          icon: isSaving
              ? const BusyIcon()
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
        final compact =
            constraints.maxWidth < 520 ||
            MediaQuery.textScalerOf(context).scale(16) > 20;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            status,
            const SizedBox(height: 12),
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
          ],
        );
      },
    );
  }
}
