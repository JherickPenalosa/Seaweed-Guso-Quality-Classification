import 'package:mobile/widgets/loading_skeleton.dart';

import 'dart:io';

import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../../providers/settings_provider.dart';
import 'history_date.dart';
import '../../widgets/guso_background.dart';

import '../../app/theme.dart';
import '../../models/classification_record.dart';
import '../../widgets/classification_report.dart';

class HistoryDetailScreen extends StatelessWidget {
  final ClassificationRecord record;

  const HistoryDetailScreen({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    final light = context.select<SettingsProvider, bool>((s) => s.lightMode);
    return Theme(
      data: light ? AppTheme.lightTheme : Theme.of(context),
      child: Builder(builder: (context) => _page(context, light)),
    );
  }

  Widget _page(BuildContext context, bool light) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: light ? colors.surface : AppColors.background,
      appBar: AppBar(
        backgroundColor: light ? colors.surface : AppColors.surfaceDark,
        foregroundColor: light ? colors.onSurface : AppColors.textPrimary,
        elevation: 0,
        title: const Text('Saved result'),
      ),
      body: GusoBackground(
        light: light,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Record #${record.id}',
                style: TextStyle(
                  color: light ? colors.primary : AppColors.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                historyDate(context, record.createdAt),
                style: TextStyle(
                  color: light
                      ? colors.onSurfaceVariant
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              _buildImage(light, colors),
              const SizedBox(height: AppSpacing.lg),
              ClassificationReport(result: record.result),
              const SizedBox(height: AppSpacing.lg),
              if (record.imagePath.isNotEmpty)
                ExpansionTile(
                  title: const Text('Image location'),
                  childrenPadding: const EdgeInsets.all(16),
                  children: [
                    SelectableText(
                      record.imagePath,
                      style: TextStyle(
                        color: light
                            ? colors.onSurfaceVariant
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage(bool light, ColorScheme colors) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.large),
      child: AspectRatio(
        aspectRatio: 1,
        child: Image.file(
          File(record.imagePath),
          frameBuilder: photoFrame,
          width: double.infinity,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: light ? colors.surface : AppColors.surfaceDark,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.broken_image_outlined,
                      color: light
                          ? colors.onSurfaceVariant
                          : AppColors.textMuted,
                      size: 52,
                    ),
                    SizedBox(height: AppSpacing.sm),
                    Text(
                      'Image unavailable',
                      style: TextStyle(
                        color: light
                            ? colors.onSurfaceVariant
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
