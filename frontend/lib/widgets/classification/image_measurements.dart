import 'package:flutter/material.dart';

import '../../app/theme.dart';

class ImageMeasurements extends StatelessWidget {
  const ImageMeasurements({
    super.key,
    required this.features,
    required this.showImageQuality,
  });

  final Map<String, dynamic> features;
  final bool showImageQuality;

  Map<String, dynamic>? _section(String name) {
    final value = features[name];
    return value is Map ? Map<String, dynamic>.from(value) : null;
  }

  @override
  Widget build(BuildContext context) {
    final colorInfo = _section('color');
    final photoInfo = showImageQuality ? _section('image_quality') : null;
    final textureInfo = _section('texture');

    final shares = <MapEntry<String, double>>[];
    final distribution = colorInfo?['color_distribution'];
    if (distribution is Map) {
      for (final item in distribution.entries) {
        final amount = item.value;
        if (amount is num && amount.isFinite) {
          shares.add(
            MapEntry(
              item.key.toString(),
              amount.toDouble().clamp(0.0, 100.0).toDouble(),
            ),
          );
        }
      }
      shares.sort((a, b) => b.value.compareTo(a.value));
    }

    final measurements = <Widget>[];
    final width = photoInfo?['width'];
    final height = photoInfo?['height'];
    if (width is num && width.isFinite && height is num && height.isFinite) {
      measurements.add(
        _Metric(
          title: 'Image resolution',
          value: '${width.toInt()} × ${height.toInt()} pixels',
        ),
      );
    }
    for (final entry in [
      ('Brightness (0–255)', photoInfo?['brightness']),
      ('Contrast', photoInfo?['contrast']),
      ('Sharpness score', photoInfo?['sharpness_score']),
      ('Texture variation', textureInfo?['texture_variation']),
      ('Visible edge pixels', textureInfo?['edge_density_percentage']),
    ]) {
      final value = entry.$2;
      if (value is num && value.isFinite) {
        final suffix = entry.$1 == 'Visible edge pixels' ? '%' : '';
        measurements.add(
          _Metric(title: entry.$1, value: '${value.toStringAsFixed(2)}$suffix'),
        );
      }
    }

    final analyzedPixelPercentage = colorInfo?['analyzed_pixel_percentage'];
    final issues = photoInfo?['issues'];
    final validIssues = issues is List
        ? issues.whereType<String>().where((s) => s.trim().isNotEmpty).toList()
        : <String>[];

    if (shares.isEmpty && measurements.isEmpty && validIssues.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: Border.all(color: AppColors.disabled),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.bar_chart_rounded, color: AppColors.primary, size: 23),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Image measurements',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (shares.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text(
              'Image color distribution',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            for (final share in shares) ...[
              _ColorShareBar(label: share.key, percentage: share.value),
              const SizedBox(height: 12),
            ],
            if (analyzedPixelPercentage is num &&
                analyzedPixelPercentage.isFinite) ...[
              const SizedBox(height: 3),
              Text(
                '${analyzedPixelPercentage.toStringAsFixed(2)}% of photo pixels '
                'were included in color analysis.',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
            const SizedBox(height: 8),
            const Text(
              'Bars show the share of detected colors among analyzed '
              'colored pixels in the whole photo, including its background. '
              'They do not measure seaweed health or freshness.',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                height: 1.45,
              ),
            ),
          ],
          if (measurements.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Divider(color: AppColors.disabled),
            const SizedBox(height: 12),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              shape: const Border(),
              iconColor: AppColors.primary,
              collapsedIconColor: AppColors.textSecondary,
              title: Text(
                showImageQuality
                    ? 'Photo and texture statistics'
                    : 'Texture statistics',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              expandedAlignment: Alignment.centerLeft,
              children: [
                Wrap(spacing: 12, runSpacing: 12, children: measurements),
              ],
            ),
          ],
          if (validIssues.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text(
              'Photo-quality checks',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            for (final issue in validIssues)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '• $issue',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _ColorShareBar extends StatelessWidget {
  const _ColorShareBar({required this.label, required this.percentage});

  final String label;
  final double percentage;

  Color get _barColor {
    switch (label.trim().toLowerCase()) {
      case 'green':
        return const Color(0xFF78D647);
      case 'brown':
        return const Color(0xFFA8774F);
      case 'red':
        return const Color(0xFFE56767);
      case 'orange':
        return const Color(0xFFF2A35A);
      case 'yellow':
        return const Color(0xFFE5CB56);
      case 'blue':
        return const Color(0xFF66A9E8);
      case 'purple':
        return const Color(0xFFAF8ADD);
      case 'pink':
        return const Color(0xFFE897B8);
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ),
            Text(
              '${percentage.toStringAsFixed(2)}%',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: LinearProgressIndicator(
            value: percentage / 100,
            minHeight: 13,
            backgroundColor: AppColors.disabled,
            color: _barColor,
          ),
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 165),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.small),
        border: Border.all(color: AppColors.disabled),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
