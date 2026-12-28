import '../../widgets/common/busy_indicator.dart';

import 'package:mobile/widgets/loading_skeleton.dart';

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
  const HistoryScreen({super.key, this.onClassify});
  final VoidCallback? onClassify;

  @override
  Widget build(BuildContext context) {
    final light = context.select<SettingsProvider, bool>((s) => s.lightMode);
    return Theme(
      data: light ? AppTheme.lightTheme : Theme.of(context),
      child: Builder(builder: _page),
    );
  }

  Widget _page(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final history = context.watch<ClassificationProvider>();
    final settings = context.watch<SettingsProvider>();
    final records = history.records;
    final count = records.length;
    final busy = history.isLoadingHistory || history.isDeletingHistory;
    final error = history.historyError;
    return Scaffold(
      body: GusoBackground(
        light: colors.isLight,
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
                            Row(
                              children: [
                                Icon(
                                  Icons.history_rounded,
                                  color: colors.primary,
                                  size: 28,
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'History',
                                    style: TextStyle(
                                      color: colors.heading,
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
                              style: TextStyle(
                                color: colors.description,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Refresh history',
                        onPressed: busy ? null : history.loadSavedHistory,
                        icon: Icon(
                          Icons.refresh_rounded,
                          color: colors.primary,
                        ),
                      ),
                      if (records.isNotEmpty)
                        PopupMenuButton<String>(
                          enabled: !busy,
                          tooltip: 'History options',
                          color: colors.surface,
                          onSelected: (value) {
                            if (value == 'clear') {
                              _showClearHistoryDialog(context);
                            }
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: 'clear',
                              child: Text(
                                'Clear history',
                                style: TextStyle(
                                  color: colors.isLight
                                      ? colors.error
                                      : const Color(0xFFFFA49A),
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              if (history.isLoadingHistory && records.isNotEmpty)
                if (MediaQuery.disableAnimationsOf(context))
                  SliverToBoxAdapter(
                    child: Semantics(
                      liveRegion: true,
                      child: const Center(child: Text('Refreshing history...')),
                    ),
                  )
                else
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
                          Icon(
                            Icons.error_outline,
                            color: (colors.isLight
                                ? const Color(0xFF805300)
                                : AppColors.warning),
                            size: 32,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            error,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: colors.heading),
                          ),
                          TextButton(
                            onPressed: history.loadSavedHistory,
                            child: Text('Retry'),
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
                          ? const HistorySkeleton()
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(
                                  radius: 30,
                                  backgroundColor: (colors.isLight
                                      ? colors.primaryContainer
                                      : AppColors.primaryDark),
                                  child: Icon(
                                    Icons.history_rounded,
                                    size: 32,
                                    color: colors.primary,
                                  ),
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'No saved results yet',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: colors.heading,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'After classifying a photo, tap Save result to see it here.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: colors.description,
                                    height: 1.5,
                                  ),
                                ),
                                if (onClassify != null) ...[
                                  const SizedBox(height: 16),
                                  FilledButton.icon(
                                    onPressed: onClassify,
                                    icon: const Icon(
                                      Icons.add_photo_alternate_outlined,
                                    ),
                                    label: const Text('Go to Classify'),
                                  ),
                                ],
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
    final colors = Theme.of(context).colorScheme;
    final result = record.result;
    final grade = result.qualityGrade;
    final accent = ClassificationReport.gradeColor(
      grade,
      light: colors.isLight,
    );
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
        color: colors.surface,
        elevation: colors.isLight ? 4 : 0,
        shadowColor: colors.isLight ? const Color(0x40124D30) : null,
        surfaceTintColor: colors.isLight ? Colors.transparent : null,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: colors.panelBorder),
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
                              color: accent,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                          if (record.species != 'Unknown' &&
                              record.species != 'Species not verified')
                            Text(
                              record.species,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: colors.heading,
                              ),
                            ),
                          const SizedBox(height: 4),
                          Text(
                            historyDate(context, record.createdAt),
                            style: TextStyle(
                              color: colors.description,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: colors.description,
                      size: 20,
                    ),
                  ],
                ),
                if (details.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  if (colors.isLight) ...[
                    Divider(height: 1, color: colors.panelBorder),
                    const SizedBox(height: 12),
                  ],
                  Wrap(
                    spacing: 14,
                    runSpacing: 6,
                    children: [
                      for (final detail in details)
                        Text(
                          detail,
                          style: TextStyle(
                            color: colors.description,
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
          frameBuilder: photoFrame,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            final colors = Theme.of(context).colorScheme;
            return Container(
              color: colors.inset,
              child: Center(
                child: Icon(
                  Icons.broken_image_outlined,
                  color: colors.description,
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
    final colors = Theme.of(context).colorScheme;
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
                backgroundColor: colors.surface,
                title: Text(
                  'Clear history?',
                  style: TextStyle(color: colors.heading),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'This permanently deletes all saved classifications '
                      'and their images from your account. '
                      'This action cannot be undone.',
                      style: TextStyle(color: colors.description),
                    ),
                    if (isWorking) ...[
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: BusyIndicator(
                              semanticsLabel: 'Clearing history',
                              strokeWidth: 2,
                            ),
                          ),
                          SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              'Deleting saved classifications...',
                              style: TextStyle(color: colors.description),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (errorMessage != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        errorMessage!,
                        style: TextStyle(color: colors.error),
                      ),
                    ],
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: isWorking
                        ? null
                        : () => Navigator.of(dialogContext).pop(false),
                    child: Text('Cancel'),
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
                    child: Text(
                      'Delete all',
                      style: TextStyle(color: colors.error),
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
