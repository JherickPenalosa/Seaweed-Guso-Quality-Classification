import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../data/seaweed_data.dart';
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
    this.imageLocation,
  });

  final ClassificationResult result;
  final bool olderRecord;
  final String? imageLocation;

  factory ClassificationReport.saved(SavedClassificationSummary summary) {
    // Use the stored snapshot without running the classifier again.
    return ClassificationReport(
      key: ValueKey(summary.id),
      olderRecord: !summary.hasFullReport,
      imageLocation: [
        if (summary.fileName?.isNotEmpty == true) summary.fileName!,
        if (summary.hasImage)
          '/history/${summary.id}/image'
        else
          'No stored image is available.',
      ].join('\n'),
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
    final colors = Theme.of(context).colorScheme;
    if (result.isUnverified) {
      return Semantics(
        liveRegion: true,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colors.isLight
                ? const Color(0xFFFFF6DC)
                : const Color(0xFF29230F),
            border: Border.all(color: colors.caution.withValues(alpha: .6)),
            borderRadius: BorderRadius.circular(AppRadius.large),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.warning_amber_rounded, color: colors.caution),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      switch (result.eligibilityStatus) {
                        'not_seaweed' => 'No seaweed detected',
                        'other_seaweed' => 'Unsupported seaweed',
                        _ => 'Image not verified',
                      },
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: colors.caution,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No quality grade was assigned. This image cannot be saved to History.',
                      style: TextStyle(
                        color: colors.heading,
                        fontSize: 16,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      switch (result.eligibilityStatus) {
                        'not_seaweed' => 'Choose a photo with guso clearly visible in the frame.',
                        'other_seaweed' => 'Only guso (Kappaphycus) is supported. Choose a close-up of guso.',
                        'uncertain' => 'Try a sharper close-up of guso in even lighting with a plain background.',
                        _ =>
                          result.message.trim().isEmpty
                              ? 'Upload a clear, well-lit photo of guso to try again.'
                              : result.message,
                      },
                      style: TextStyle(color: colors.description, height: 1.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    final seaweed = SeaweedData.seaweeds
        .where(
          (item) =>
              item.englishName.toLowerCase() ==
              result.species?.trim().toLowerCase(),
        )
        .firstOrNull;
    final shape = RoundedRectangleBorder(
      side: BorderSide(color: colors.panelBorder),
      borderRadius: BorderRadius.circular(16),
    );
    Widget section(String title, List<Widget> children) => ExpansionTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      backgroundColor: colors.surface,
      collapsedBackgroundColor: colors.surface,
      collapsedTextColor: colors.heading,
      collapsedIconColor: colors.description,
      textColor: colors.primary,
      iconColor: colors.primary,
      shape: shape,
      collapsedShape: shape,
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      children: children,
    );
    Widget detail(String label, String value) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: colors.description)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: colors.heading, height: 1.45)),
        ],
      ),
    );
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
          Text(
            'Detailed image measurements were not stored with this older record.',
            style: TextStyle(color: colors.description),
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
        const SizedBox(height: 16),
        section('About this assessment', [
          if (result.modelName.toLowerCase() == 'mobilenet_v3_large_quality')
            Text(
              'The model assesses quality. It does not identify the species.',
              style: TextStyle(color: colors.description),
            ),
          if (seaweed != null) ...[
            detail('Common name', seaweed.englishName),
            detail('Local name', seaweed.bisayaName),
            detail('Scientific name', seaweed.scientificName),
            detail('Description', seaweed.englishDescription),
          ],
          detail('Model', result.modelName),
        ]),
        if (imageLocation != null) ...[
          const SizedBox(height: 12),
          section('Image location', [
            SelectableText(
              imageLocation!,
              style: TextStyle(color: colors.description, height: 1.5),
            ),
          ]),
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
    final colors = Theme.of(context).colorScheme;
    final grade = result.qualityGrade!;
    final accent = switch (grade.toLowerCase()) {
      'fresh' => colors.primary,
      'regular' => colors.caution,
      'poor' => colors.isLight ? colors.error : const Color(0xFFFF8888),
      _ => colors.heading,
    };
    final qualityOnly =
        result.modelName.toLowerCase() == 'mobilenet_v3_large_quality';
    final confidence =
        result.qualityConfidencePercentage ??
        (qualityOnly ? result.confidence : null);
    final caption = TextStyle(color: colors.description, fontSize: 14);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        boxShadow: colors.panelShadow,
        color: colors.surface,
        gradient: colors.isLight
            ? LinearGradient(
                colors: [
                  colors.surface,
                  Color.alphaBlend(
                    accent.withValues(alpha: .08),
                    colors.surface,
                  ),
                ],
              )
            : null,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: accent.withValues(alpha: .45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            header: true,
            child: Text('Quality grade', style: caption),
          ),
          Semantics(
            liveRegion: true,
            label: 'Quality grade: $grade',
            excludeSemantics: true,
            child: Text(
              grade,
              style: TextStyle(
                color: accent,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (showConfidence && confidence != null && confidence.isFinite) ...[
            const SizedBox(height: 14),
            Text(
              'Model confidence  ${confidence.toStringAsFixed(2)}%',
              style: TextStyle(
                color: colors.heading,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: (confidence / 100).clamp(0.0, 1.0).toDouble(),
              minHeight: 7,
              borderRadius: BorderRadius.circular(8),
              color: accent,
              backgroundColor: colors.panelBorder,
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
