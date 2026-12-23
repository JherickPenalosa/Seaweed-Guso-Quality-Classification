import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../models/classification_result.dart';

/// Displays photographic measurements separately from the AI quality grade.
/// These measurements cover the whole image, not segmented seaweed tissue.
class CharacteristicsPanel extends StatelessWidget {
  final ClassificationResult result;
  final bool showImageQuality;

  const CharacteristicsPanel({
    super.key,
    required this.result,
    required this.showImageQuality,
  });

  static bool _hasMeasurement(String value) {
    final normalized = value.trim().toLowerCase();
    return normalized.isNotEmpty &&
        normalized != 'not analyzed' &&
        normalized != 'not separately analyzed' &&
        normalized != 'not available' &&
        normalized != 'unknown' &&
        normalized != 'n/a';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hasColor = _hasMeasurement(result.color);
    final hasTexture = _hasMeasurement(result.visualTexture);
    final hasPhotoQuality =
        showImageQuality && _hasMeasurement(result.imageQuality);

    // Only show these additional fields when the backend has genuinely
    // supplied an observation. Never invent a surface or defect assessment.
    final hasSurface = _hasMeasurement(result.surfaceCondition);
    final hasDefects = _hasMeasurement(result.visibleDefects);

    final hasMeasurements =
        hasColor || hasTexture || hasPhotoQuality || hasSurface || hasDefects;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        boxShadow: colors.panelShadow,
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: colors.panelBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tune_outlined, color: colors.primary, size: 25),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Image characteristics',
                  style: TextStyle(
                    color: colors.heading,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Measurements from the uploaded photograph. These are different '
            'from the AI quality grade (Fresh, Regular, or Poor).',
            style: TextStyle(
              color: colors.description,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 22),

          if (hasMeasurements)
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final columns = width >= 810 && showImageQuality
                    ? 3
                    : width >= 520
                    ? 2
                    : 1;

                const spacing = 14.0;
                final itemWidth = (width - spacing * (columns - 1)) / columns;

                final items = <Widget>[
                  _CharacteristicItem(
                    icon: Icons.palette_outlined,
                    title: 'Dominant Color',
                    value: hasColor ? result.color : 'Not analyzed',
                    description:
                        'Most prominent color in the photograph, including '
                        'the background.',
                  ),
                  _CharacteristicItem(
                    icon: Icons.texture_outlined,
                    title: 'Visual Texture',
                    value: hasTexture ? result.visualTexture : 'Not analyzed',
                    description:
                        'Visible edge and texture detail; not a direct '
                        'measurement of seaweed health.',
                  ),
                  if (showImageQuality)
                    _CharacteristicItem(
                      icon: Icons.image_outlined,
                      title: 'Photo Quality',
                      value: hasPhotoQuality
                          ? result.imageQuality
                          : 'Not analyzed',
                      description:
                          'Photographic assessment, not the Fresh, Regular, '
                          'or Poor quality prediction.',
                    ),
                  if (hasSurface)
                    _CharacteristicItem(
                      icon: Icons.visibility_outlined,
                      title: 'Surface Condition',
                      value: result.surfaceCondition,
                      description: 'An observation provided by the backend.',
                    ),
                  if (hasDefects)
                    _CharacteristicItem(
                      icon: Icons.warning_amber_rounded,
                      title: 'Visible Defects',
                      value: result.visibleDefects,
                      description: 'An observation provided by the backend.',
                    ),
                ];

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final item in items)
                      SizedBox(width: itemWidth, child: item),
                  ],
                );
              },
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colors.inset,
                borderRadius: BorderRadius.circular(AppRadius.medium),
                border: Border.all(color: colors.panelBorder),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: colors.primary),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'No image measurements are available for this upload.',
                      style: TextStyle(
                        color: colors.description,
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 18),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.inset,
              borderRadius: BorderRadius.circular(AppRadius.medium),
              border: Border.all(color: colors.panelBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: colors.primary, size: 20),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Measurements include the image background. They do not '
                    'independently verify species, freshness, surface '
                    'condition, or physical defects.',
                    style: TextStyle(
                      color: colors.description,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CharacteristicItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String description;

  const _CharacteristicItem({
    required this.icon,
    required this.title,
    required this.value,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.inset,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: Border.all(color: colors.panelBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: colors.workspaceIcon,
              borderRadius: BorderRadius.circular(AppRadius.small),
            ),
            child: Icon(icon, color: colors.primary, size: 22),
          ),
          const SizedBox(height: 14),

          Text(
            title,
            style: TextStyle(
              color: colors.muted,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            value,
            style: TextStyle(
              color: colors.heading,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            description,
            style: TextStyle(
              color: colors.description,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
