import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../models/classification_record.dart';
import '../../providers/classification_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/classification_report.dart';
import '../../widgets/guso_background.dart';
import 'history_date.dart';
import 'history_detail_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final history = context.watch<ClassificationProvider>();
    final settings = context.watch<SettingsProvider>();
    final records = history.records;
    final count = records.length;
    final busy = history.isLoadingHistory || history.isDeletingHistory;
    final error = history.historyError;
    return Scaffold(
      body: GusoBackground(
        child: RefreshIndicator(
          onRefresh: history.loadSavedHistory,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.history_rounded,
                                  color: AppColors.primary,
                                  size: 28,
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'History',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 28,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -.6,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              count == 0
                                  ? 'Saved classifications'
                                  : '$count saved classification${count == 1 ? '' : 's'}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Refresh history',
                        onPressed: busy ? null : history.loadSavedHistory,
                        icon: const Icon(
                          Icons.refresh_rounded,
                          color: AppColors.primary,
                        ),
                      ),
                      if (records.isNotEmpty)
                        PopupMenuButton<String>(
                          enabled: !busy,
                          tooltip: 'History options',
                          color: AppColors.surface,
                          onSelected: (value) {
                            if (value == 'clear') {
                              _showClearHistoryDialog(context);
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'clear',
                              child: Text(
                                'Clear history',
                                style: TextStyle(color: Color(0xFFFFA49A)),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              if (history.isLoadingHistory && records.isNotEmpty)
                const SliverToBoxAdapter(
                  child: LinearProgressIndicator(
                    semanticsLabel: 'Refreshing history',
                  ),
                ),
              if (error != null && !busy)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Semantics(
                      liveRegion: true,
                      child: Column(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: AppColors.warning,
                            size: 32,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            error,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white),
                          ),
                          TextButton(
                            onPressed: history.loadSavedHistory,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (records.isEmpty && (error == null || busy))
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: busy
                          ? const CircularProgressIndicator(
                              semanticsLabel: 'Loading history',
                            )
                          : const Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(
                                  radius: 30,
                                  backgroundColor: AppColors.primaryDark,
                                  child: Icon(
                                    Icons.history_rounded,
                                    size: 32,
                                    color: AppColors.primary,
                                  ),
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'No saved results yet',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'After classifying a photo, tap Save result to see it here.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                sliver: SliverList.builder(
                  itemCount: count,
                  itemBuilder: (context, index) =>
                      _recordCard(context, records[index], settings),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _recordCard(
    BuildContext context,
    ClassificationRecord record,
    SettingsProvider settings,
  ) {
    final result = record.result;
    final grade = result.qualityGrade;
    final details = [
      if (settings.showConfidence && result.hasConfidence)
        '${record.formattedConfidence} confidence',
      if (settings.showImageQuality && result.hasImageQuality)
        'Photo quality: ${result.imageQuality}',
    ];
    return Padding(
      key: ValueKey(record.id),
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: AppColors.borderLight),
          borderRadius: BorderRadius.circular(AppRadius.large),
        ),
        child: InkWell(
          onTap: () {
            context.read<ClassificationProvider>().selectRecord(record);
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => HistoryDetailScreen(record: record),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _buildThumbnail(record),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            grade ?? 'Grade unavailable',
                            style: TextStyle(
                              color: ClassificationReport.gradeColor(grade),
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                          if (record.species != 'Unknown' &&
                              record.species != 'Species not verified')
                            Text(
                              record.species,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: Colors.white,
                              ),
                            ),
                          const SizedBox(height: 4),
                          Text(
                            historyDate(context, record.createdAt),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                  ],
                ),
                if (details.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 14,
                    runSpacing: 6,
                    children: [
                      for (final detail in details)
                        Text(
                          detail,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail(ClassificationRecord record) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.medium),
      child: SizedBox(
        width: 76,
        height: 76,
        child: Image.file(
          File(record.imagePath),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: AppColors.surfaceDark,
              child: const Center(
                child: Icon(
                  Icons.broken_image_outlined,
                  color: AppColors.textMuted,
                  size: 28,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _showClearHistoryDialog(BuildContext context) async {
    final provider = context.read<ClassificationProvider>();

    if (provider.isDeletingHistory) {
      return;
    }

    final didClear = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        bool isWorking = false;
        String? errorMessage;

        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return PopScope(
              canPop: !isWorking,
              child: AlertDialog(
                scrollable: true,
                backgroundColor: AppColors.surface,
                title: const Text(
                  'Clear history?',
                  style: TextStyle(color: AppColors.textPrimary),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'This permanently deletes all saved classifications '
                      'and their images from your account. '
                      'This action cannot be undone.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    if (isWorking) ...[
                      const SizedBox(height: AppSpacing.md),
                      const Row(
                        children: [
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              'Deleting saved classifications...',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (errorMessage != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        errorMessage!,
                        style: const TextStyle(color: AppColors.error),
                      ),
                    ],
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: isWorking
                        ? null
                        : () => Navigator.of(dialogContext).pop(false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: isWorking
                        ? null
                        : () async {
                            setDialogState(() {
                              isWorking = true;
                              errorMessage = null;
                            });

                            final succeeded = await provider.clearHistory();

                            if (!dialogContext.mounted) return;

                            if (succeeded) {
                              Navigator.of(dialogContext).pop(true);
                              return;
                            }

                            setDialogState(() {
                              isWorking = false;
                              errorMessage =
                                  provider.historyError ??
                                  'Could not clear History. Please try again.';
                            });
                          },
                    child: const Text(
                      'Delete all',
                      style: TextStyle(color: AppColors.error),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (!context.mounted || didClear != true) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved classification history deleted.')),
    );
  }
}
