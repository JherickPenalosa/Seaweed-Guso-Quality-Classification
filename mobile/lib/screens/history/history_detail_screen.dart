import 'dart:io';

import 'package:flutter/material.dart';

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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceDark,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: const Text('Saved result'),
      ),
      body: GusoBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Record #${record.id}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                historyDate(context, record.createdAt),
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              _buildImage(),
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
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.large),
      child: AspectRatio(
        aspectRatio: 1,
        child: Image.file(
          File(record.imagePath),
          width: double.infinity,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: AppColors.surfaceDark,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.broken_image_outlined,
                      color: AppColors.textMuted,
                      size: 52,
                    ),
                    SizedBox(height: AppSpacing.sm),
                    Text(
                      'Image unavailable',
                      style: TextStyle(color: AppColors.textMuted),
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
