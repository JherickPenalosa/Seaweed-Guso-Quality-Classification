import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../models/classification_record.dart';
import '../../models/classification_result.dart';
import '../../providers/settings_provider.dart';
import 'characteristics_panel.dart';
import 'classification_summary.dart';
import 'image_measurements.dart';

class ClassificationReport extends StatelessWidget {
  const ClassificationReport({
    super.key,
    required this.result,
    this.olderRecord = false,
  });

  final ClassificationResult result;
  final bool olderRecord;

  factory ClassificationReport.saved(SavedClassificationSummary summary) {
    // Use the stored snapshot without running the classifier again.
    return ClassificationReport(
      key: ValueKey(summary.id),
      olderRecord: !summary.hasFullReport,
      result: ClassificationResult.fromApiResponse({
        'result': <String, dynamic>{
          'classification_id': summary.id,
          'species': summary.reportedSpecies,
          'model_name': summary.modelName,
          'quality_grade': summary.reportedQualityGrade ?? summary.qualityGrade,
          'quality_confidence_percentage':
              summary.reportedQualityConfidencePercentage ??
              summary.confidencePercentage,
          'color': summary.reportedColor,
          'image_quality': summary.reportedImageQuality,
          'visual_texture': summary.reportedVisualTexture,
          'image_features': summary.reportedImageFeatures,
        },
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (result.isUnverified) {
      return Semantics(
        liveRegion: true,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF29230F),
            border: Border.all(color: AppColors.warning.withValues(alpha: .6)),
            borderRadius: BorderRadius.circular(AppRadius.large),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppColors.warning),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Image not verified',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.warning,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'No quality grade was assigned. This image cannot be saved to History.',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      result.message.trim().isEmpty
                          ? 'Upload a clear, well-lit photo of guso to try again.'
                          : result.message,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    final settings = context.watch<SettingsProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (result.qualityGrade == null)
          ClassificationSummary(result: result)
        else
          _GradePanel(result: result, showConfidence: settings.showConfidence),
        const SizedBox(height: 18),
        if (olderRecord)
          const Text(
            'Detailed image measurements were not stored with this older record.',
            style: TextStyle(color: AppColors.textSecondary),
          )
        else
          CharacteristicsPanel(
            result: result,
            showImageQuality: settings.showImageQuality,
          ),
        if (result.imageFeatures case final features?) ...[
          const SizedBox(height: 18),
          ImageMeasurements(
            features: features,
            showImageQuality: settings.showImageQuality,
          ),
        ],
      ],
    );
  }
}

class _GradePanel extends StatelessWidget {
  const _GradePanel({required this.result, required this.showConfidence});
  final ClassificationResult result;
  final bool showConfidence;

  @override
  Widget build(BuildContext context) {
    final grade = result.qualityGrade!;
    final accent = switch (grade.toLowerCase()) {
      'fresh' => AppColors.primary,
      'regular' => AppColors.warning,
      'poor' => const Color(0xFFFF8888),
      _ => AppColors.textPrimary,
    };
    final qualityOnly =
        result.modelName.toLowerCase() == 'mobilenet_v3_large_quality';
    final confidence =
        result.qualityConfidencePercentage ??
        (qualityOnly ? result.confidence : null);
    const caption = TextStyle(color: AppColors.textSecondary, fontSize: 14);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: accent.withValues(alpha: .45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Quality grade', style: caption),
          Text(
            grade,
            style: TextStyle(
              color: accent,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (showConfidence && confidence != null && confidence.isFinite) ...[
            const SizedBox(height: 14),
            Text(
              'Model confidence  ${confidence.toStringAsFixed(2)}%',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: (confidence / 100).clamp(0.0, 1.0).toDouble(),
              minHeight: 7,
              borderRadius: BorderRadius.circular(8),
              color: AppColors.primary,
              backgroundColor: AppColors.disabled,
            ),
          ],
          if (result.species != null) ...[
            const SizedBox(height: 16),
            Text(
              qualityOnly
                  ? 'Target: ${result.species}. The model assesses quality only. Species identity is not verified.'
                  : 'Species: ${result.species}',
              style: caption,
            ),
          ],
          const SizedBox(height: 10),
          Text('Model: ${result.modelName}', style: caption),
        ],
      ),
    );
  }
}
