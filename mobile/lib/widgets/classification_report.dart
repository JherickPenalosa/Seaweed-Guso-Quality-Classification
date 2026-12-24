import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/theme.dart';
import '../data/seaweed_data.dart';
import '../models/classification_result.dart';
import '../providers/settings_provider.dart';

class ClassificationReport extends StatelessWidget {
  const ClassificationReport({super.key, required this.result});
  final ClassificationResult result;

  static Color gradeColor(String? grade, {bool light = false}) =>
      switch (grade?.toLowerCase()) {
        'fresh' => light ? const Color(0xFF197333) : AppColors.primary,
        'regular' => light ? const Color(0xFF805300) : AppColors.warning,
        'poor' => light ? const Color(0xFFAB2727) : const Color(0xFFFF8888),
        _ => light ? AppTheme.lightTheme.colorScheme.onSurface : Colors.white,
      };

  @override
  Widget build(BuildContext context) {
    final light = context.select<SettingsProvider, bool>((s) => s.lightMode);
    return Theme(
      data: light ? AppTheme.lightTheme : Theme.of(context),
      child: _ReportContent(result, light),
    );
  }
}

class _ReportContent extends StatelessWidget {
  const _ReportContent(this.result, this.light);
  final ClassificationResult result;
  final bool light;

  ColorScheme get _palette => AppTheme.lightTheme.colorScheme;
  Color get _ink => light ? _palette.onSurface : Colors.white;
  Color get _muted =>
      light ? _palette.onSurfaceVariant : AppColors.textSecondary;
  Color get _surface => light ? _palette.surface : AppColors.surface;
  Color get _inset => light ? const Color(0xFFF4FAF5) : AppColors.surfaceDark;
  Color get _edge => light ? _palette.outlineVariant : AppColors.borderLight;
  Color get _primary => light ? _palette.primary : AppColors.primary;
  List<BoxShadow>? get _shadow => light
      ? const [
          BoxShadow(
            color: Color(0x15124D30),
            blurRadius: 22,
            offset: Offset(0, 7),
          ),
        ]
      : null;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final grade = result.qualityGrade;
    final accent = ClassificationReport.gradeColor(grade, light: light);
    final seaweed = SeaweedData.findByClassificationLabel(result.species);
    final knownTarget =
        result.species != 'Unknown' && result.species != 'Species not verified';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: _surface,
            gradient: light
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      _surface,
                      Color.alphaBlend(accent.withValues(alpha: .09), _surface),
                    ],
                  )
                : null,
            boxShadow: _shadow,
            borderRadius: BorderRadius.circular(AppRadius.large),
            border: Border.all(color: accent.withValues(alpha: .5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quality grade',
                style: TextStyle(color: _muted, fontSize: 15),
              ),
              const SizedBox(height: 4),
              Text(
                grade ?? 'Not analyzed',
                style: TextStyle(
                  color: accent,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (settings.showConfidence &&
                  result.hasQualityGrade &&
                  result.hasConfidence) ...[
                const SizedBox(height: 10),
                Text(
                  'Model confidence  ${result.formattedConfidence}',
                  style: TextStyle(color: _ink, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: (result.confidencePercentage / 100).clamp(0.0, 1.0),
                  color: accent,
                  backgroundColor: light
                      ? accent.withValues(alpha: .14)
                      : _edge,
                  semanticsLabel: 'Model confidence',
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(8),
                ),
              ],
              if (knownTarget) _detail('Target seaweed', result.species),
              if (result.hasSummary &&
                  result.summary != 'Classification successful.')
                _detail('Summary', result.summary!),
            ],
          ),
        ),
        if (result.hasObservedCharacteristics ||
            (settings.showImageQuality && result.hasImageQuality)) ...[
          const SizedBox(height: 16),
          _panel('Image characteristics', [
            if (result.hasColor) _detail('Dominant color', result.color!),
            if (result.hasVisualTexture)
              _detail('Visual texture', result.visualTexture!),
            if (settings.showImageQuality && result.hasImageQuality)
              _detail('Photo quality', result.imageQuality!),
            if (result.hasSurfaceCondition)
              _detail('Surface condition', result.surfaceCondition!),
            if (result.hasVisibleDefects)
              _detail('Visible defects', result.visibleDefects!),
          ]),
        ],
        const SizedBox(height: 16),
        if (result.hasSavedImageMeasurements)
          _measurements(context, settings.showImageQuality)
        else
          Text(
            'No image measurements are available for this result.',
            style: TextStyle(color: _muted),
          ),
        if (seaweed != null || result.modelName != null) ...[
          const SizedBox(height: 12),
          ExpansionTile(
            title: Text('About this assessment'),
            textColor: _primary,
            iconColor: _primary,
            collapsedBackgroundColor: _inset,
            backgroundColor: _inset,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            collapsedShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'The model assesses quality. It does not identify the species.',
                style: TextStyle(color: _muted),
              ),
              if (seaweed != null) ...[
                _detail('Common name', seaweed.englishName),
                _detail('Local name', seaweed.bisayaName),
                _detail('Scientific name', seaweed.scientificName),
                _detail('Description', seaweed.englishDescription),
              ],
              if (result.modelName != null) _detail('Model', result.modelName!),
            ],
          ),
        ],
      ],
    );
  }

  Widget _panel(String title, List<Widget> children) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: _surface,
      boxShadow: _shadow,
      border: Border.all(color: _edge),
      borderRadius: BorderRadius.circular(AppRadius.large),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: _ink,
          ),
        ),
        ...children,
      ],
    ),
  );

  Widget _detail(String label, String value) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: _muted, fontSize: 13)),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            color: _ink,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );

  Widget _measurements(BuildContext context, bool showImageQuality) {
    final colorEntries =
        result.colorDistribution.entries
            .where(
              (entry) =>
                  entry.key.trim().isNotEmpty &&
                  entry.value > 0 &&
                  entry.value <= 100,
            )
            .toList()
          ..sort((a, b) => b.value.compareTo(a.value));

    final statistics = <MapEntry<String, String>>[];

    void addStatistic(String label, String? value) {
      if (value != null && value.trim().isNotEmpty) {
        statistics.add(MapEntry(label, value));
      }
    }

    if (showImageQuality) {
      addStatistic('Image resolution', result.imageResolution);
      addStatistic('Brightness (0–255)', result.brightness?.toStringAsFixed(2));
      addStatistic('Contrast', result.contrast?.toStringAsFixed(2));
      addStatistic(
        'Sharpness score',
        result.sharpnessScore?.toStringAsFixed(2),
      );
    }
    addStatistic(
      'Texture variation',
      result.textureVariation?.toStringAsFixed(2),
    );
    addStatistic(
      'Visible edge pixels',
      result.edgeDensityPercentage == null
          ? null
          : '${result.edgeDensityPercentage!.toStringAsFixed(2)}%',
    );

    final hasColorDetails =
        colorEntries.isNotEmpty || result.analyzedPixelPercentage != null;

    if (!hasColorDetails && statistics.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: _surface,
        boxShadow: _shadow,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: _edge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bar_chart_rounded, color: _primary, size: 24),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Image measurements',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(color: _ink, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          if (hasColorDetails) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Image color distribution',
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(color: _ink, fontWeight: FontWeight.w700),
            ),
            for (final entry in colorEntries) ...[
              const SizedBox(height: AppSpacing.md),
              _buildColorDistributionRow(
                context,
                colorName: entry.key,
                percentage: entry.value,
              ),
            ],
            if (result.analyzedPixelPercentage != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                '${result.analyzedPixelPercentage!.toStringAsFixed(2)}% '
                'of photo pixels were included in color analysis.',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: _muted, height: 1.4),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Color bars describe the analyzed pixels in the whole photo, '
              'including its background. They are not direct biological '
              'quality measurements.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: _muted, height: 1.4),
            ),
          ],
          if (statistics.isNotEmpty) ...[
            if (hasColorDetails) ...[
              const SizedBox(height: AppSpacing.lg),
              Divider(color: _edge),
              const SizedBox(height: AppSpacing.md),
            ] else
              const SizedBox(height: AppSpacing.lg),
            Text(
              showImageQuality
                  ? 'Photo and texture statistics'
                  : 'Texture statistics',
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(color: _ink, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.md),
            LayoutBuilder(
              builder: (context, constraints) {
                final oneColumn =
                    constraints.maxWidth < 240 ||
                    MediaQuery.textScalerOf(context).scale(14) > 17;
                final tileWidth = oneColumn
                    ? constraints.maxWidth
                    : (constraints.maxWidth - AppSpacing.sm) / 2;

                return Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final item in statistics)
                      SizedBox(
                        width: tileWidth,
                        child: _buildStatisticTile(
                          context,
                          label: item.key,
                          value: item.value,
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildColorDistributionRow(
    BuildContext context, {
    required String colorName,
    required double percentage,
  }) {
    final progress = percentage.clamp(0.0, 100.0).toDouble() / 100;
    final barColor = _colorForName(colorName);
    final readableName = colorName.trim().replaceAll('_', ' ');
    final displayedName = readableName.isEmpty
        ? colorName
        : '${readableName[0].toUpperCase()}${readableName.substring(1)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                displayedName,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: _muted),
              ),
            ),
            Text(
              '${percentage.toStringAsFixed(2)}%',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: _ink, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          child: LinearProgressIndicator(
            semanticsLabel: displayedName,
            value: progress,
            minHeight: 9,
            backgroundColor: _edge,
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ],
    );
  }

  Color _colorForName(String name) {
    switch (name.trim().toLowerCase()) {
      case 'green':
        return light ? const Color(0xFF25803D) : const Color(0xFF7DD64C);
      case 'blue':
        return light ? const Color(0xFF226EAF) : const Color(0xFF5BA5E4);
      case 'brown':
        return light ? const Color(0xFF875639) : const Color(0xFFA87B54);
      case 'yellow':
        return light ? const Color(0xFFA27B00) : const Color(0xFFE3CC55);
      case 'red':
        return light ? const Color(0xFFBC3543) : const Color(0xFFE96268);
      case 'orange':
        return light ? const Color(0xFFBF5609) : const Color(0xFFF6A658);
      case 'purple':
        return light ? const Color(0xFF8050AB) : const Color(0xFFAF89D9);
      case 'pink':
        return light ? const Color(0xFFB43978) : const Color(0xFFE49CC0);
      default:
        return _primary;
    }
  }

  Widget _buildStatisticTile(
    BuildContext context, {
    required String label,
    required String value,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 88),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: _inset,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: Border.all(color: _edge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: _muted),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: _ink, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
