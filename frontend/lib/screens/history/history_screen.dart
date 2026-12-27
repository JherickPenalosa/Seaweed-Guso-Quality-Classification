import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../widgets/layout/page_content.dart';
import '../../widgets/common/confirmation_dialog.dart';
import '../../widgets/landing/landing_background.dart';
import '../../models/classification_record.dart';
import '../../providers/classification_provider.dart';
import '../../services/history_service.dart';
import '../../widgets/classification/classification_report.dart';

import '../../widgets/common/empty_state.dart';
import '../../widgets/common/loading_state.dart';
import '../../widgets/common/status_banner.dart';
import '../../widgets/common/retry_state.dart';
import '../../widgets/common/skeleton_box.dart';

String _historyMessage(String error) {
  if (error.startsWith('Please log in') ||
      error.startsWith('Your login session') ||
      error.startsWith('You do not have permission')) {
    return error;
  }
  return 'Check your connection and try again. The service may be temporarily unavailable.';
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, this.initialRecordId});
  final int? initialRecordId;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  static const double _historyBreakpoint = 900;

  @override
  void initState() {
    super.initState();
    // The in-memory provider is empty after a browser refresh.
    // Reload persisted records from the authenticated FastAPI History API.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ClassificationProvider>().loadSavedHistory();
      }
    });
  }

  Widget _buildGradientBackground({required Widget child}) {
    final provider = context.read<ClassificationProvider>();
    final hasRecords =
        provider.savedSummaries.isNotEmpty || provider.records.isNotEmpty;
    return LandingBackground.workspace(
      child: PageContent(
        child: Column(
          children: [
            if (hasRecords && provider.historyError != null)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * .4,
                ),
                child: SingleChildScrollView(
                  child: StatusBanner(
                    kind: StatusKind.warning,
                    title: 'History could not refresh',
                    message: 'Showing previously loaded records.',
                    actionLabel: 'Retry',
                    onAction: provider.retryHistory,
                  ),
                ),
              ),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClassificationProvider>();

    final records = provider.records;
    final savedSummaries = provider.savedSummaries;

    if (provider.isLoadingHistory &&
        records.isEmpty &&
        savedSummaries.isEmpty) {
      return _buildGradientBackground(
        child: Semantics(
          liveRegion: true,
          label: 'Loading saved records',
          child: const _HistoryLoadingView(),
        ),
      );
    }

    if (provider.historyError != null &&
        records.isEmpty &&
        savedSummaries.isEmpty) {
      return _buildGradientBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: RetryState(
                title: 'Unable to Load History',
                message: _historyMessage(provider.historyError!),
                onRetry: () {
                  context.read<ClassificationProvider>().retryHistory();
                },
              ),
            ),
          ),
        ),
      );
    }

    if (savedSummaries.isNotEmpty) {
      // Server-confirmed, saved classifications, including after refresh.
      // Their images are downloaded through authenticated /history/{id}/image.
      return _buildGradientBackground(
        child: _SavedRecordsBrowser(
          summaries: savedSummaries,
          initialId:
              widget.initialRecordId ??
              int.tryParse(provider.selectedRecord?.id ?? ''),
        ),
      );
    }

    if (records.isEmpty) {
      return _buildGradientBackground(child: const _EmptyHistoryView());
    }

    final selectedRecord = provider.selectedRecord ?? records.first;

    return _buildGradientBackground(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= _historyBreakpoint;

          if (isWide) {
            return _buildWideLayout(records, selectedRecord);
          }
          return _buildCompactLayout(records, selectedRecord);
        },
      ),
    );
  }

  Widget _buildWideLayout(
    List<ClassificationRecord> records,
    ClassificationRecord selectedRecord,
  ) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        SizedBox(
          width: 280,
          child: _HistoryList(
            records: records,
            selectedRecord: selectedRecord,
            compact: false,
          ),
        ),

        Container(width: 1, color: colors.panelBorder),

        Expanded(child: _HistoryDetails(record: selectedRecord)),
      ],
    );
  }

  Widget _buildCompactLayout(
    List<ClassificationRecord> records,
    ClassificationRecord selectedRecord,
  ) {
    final colors = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      child: Column(
        children: [
          _HistoryList(
            records: records,
            selectedRecord: selectedRecord,
            compact: true,
          ),

          Container(height: 1, color: colors.panelBorder),

          _HistoryDetails(record: selectedRecord, useInternalScroll: false),
        ],
      ),
    );
  }
}

class _HistoryLoadingView extends StatelessWidget {
  const _HistoryLoadingView();

  static const double _breakpoint = 900;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= _breakpoint;

        if (isWide) {
          return Row(
            children: [
              SizedBox(width: 280, child: _HistoryListSkeleton()),

              VerticalDivider(
                width: 1,
                thickness: 1,
                color: colors.panelBorder,
              ),

              Expanded(
                child: SingleChildScrollView(child: _HistoryDetailsSkeleton()),
              ),
            ],
          );
        }

        return SingleChildScrollView(
          child: Column(
            children: [
              _HistoryCompactSkeleton(),

              Divider(height: 1, thickness: 1, color: colors.panelBorder),

              _HistoryDetailsSkeleton(),
            ],
          ),
        );
      },
    );
  }
}

class _HistoryCompactSkeleton extends StatelessWidget {
  const _HistoryCompactSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: colors.isLight ? colors.inset : AppColors.sidebar,
      padding: const EdgeInsets.all(20),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(width: 140, height: 20),

          SizedBox(height: 10),

          SkeletonBox(width: 110, height: 12),

          SizedBox(height: 20),

          Row(
            children: [
              Expanded(child: _HistoryRecordSkeleton()),

              SizedBox(width: 10),

              Expanded(child: _HistoryRecordSkeleton()),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoryListSkeleton extends StatelessWidget {
  const _HistoryListSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: colors.isLight ? colors.inset : AppColors.sidebar,
      padding: const EdgeInsets.all(20),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(width: 140, height: 20),

          SizedBox(height: 10),

          SkeletonBox(width: 110, height: 12),

          SizedBox(height: 24),

          _HistoryRecordSkeleton(),

          SizedBox(height: 10),

          _HistoryRecordSkeleton(),

          SizedBox(height: 10),

          _HistoryRecordSkeleton(),
        ],
      ),
    );
  }
}

class _HistoryRecordSkeleton extends StatelessWidget {
  const _HistoryRecordSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.inset,
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: const Row(
        children: [
          SkeletonBox(width: 52, height: 52, borderRadius: 8),

          SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 100, height: 14),

                SizedBox(height: 8),

                SkeletonBox(width: 75, height: 10),

                SizedBox(height: 6),

                SkeletonBox(width: 120, height: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryDetailsSkeleton extends StatelessWidget {
  const _HistoryDetailsSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              boxShadow: colors.panelShadow,
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppRadius.large),
              border: Border.all(color: colors.primary, width: 1.5),
            ),
            child: const Row(
              children: [
                SkeletonBox(width: 48, height: 48, borderRadius: 12),

                SizedBox(width: 16),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 220, height: 20),

                      SizedBox(height: 10),

                      SkeletonBox(width: 170, height: 12),

                      SizedBox(height: 7),

                      SkeletonBox(width: 130, height: 11),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          const SkeletonBox(
            width: double.infinity,
            height: 320,
            borderRadius: 18,
          ),

          const SizedBox(height: 24),

          const SkeletonBox(
            width: double.infinity,
            height: 180,
            borderRadius: 18,
          ),
        ],
      ),
    );
  }
}

class _HistoryList extends StatelessWidget {
  const _HistoryList({
    required this.records,
    required this.selectedRecord,
    required this.compact,
  });
  final List<ClassificationRecord> records;
  final ClassificationRecord selectedRecord;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return _RecordList<ClassificationRecord>(
      records: records,
      compact: compact,
      selectedId: selectedRecord.id,
      describe: (record) => (
        id: record.id,
        grade: record.result.qualityGrade ?? record.result.qualityClass,
        date: record.displayDate,
        name: record.fileName,
      ),
      onTap: context.read<ClassificationProvider>().selectRecord,
    );
  }
}

class _HistoryDetails extends StatelessWidget {
  final ClassificationRecord record;
  final bool useInternalScroll;

  const _HistoryDetails({required this.record, this.useInternalScroll = true});

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: useInternalScroll
          ? const EdgeInsets.only(left: 24)
          : const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _RecordHeader(record: record),

          const SizedBox(height: 24),

          _ImagePreview(record: record),

          const SizedBox(height: 24),

          ClassificationReport(
            key: ValueKey(record.id),
            result: record.result,
            imageLocation: 'Current session\n${record.fileName}',
          ),
        ],
      ),
    );

    if (useInternalScroll) {
      return SingleChildScrollView(child: content);
    }

    return content;
  }
}

class _RecordHeader extends StatelessWidget {
  final ClassificationRecord record;

  const _RecordHeader({required this.record});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        boxShadow: colors.panelShadow,
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: colors.primary, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: colors.workspaceIcon,
              borderRadius: BorderRadius.circular(AppRadius.medium),
            ),
            child: Icon(Icons.history, color: colors.primary, size: 26),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Saved classification',
                  style: TextStyle(
                    color: colors.heading,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  '${record.displayDate} · ${record.displayTitle}',
                  style: TextStyle(color: colors.description, fontSize: 14),
                ),

                const SizedBox(height: 4),

                Text(
                  record.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: colors.muted, fontSize: 13),
                ),
              ],
            ),
          ),

          const SizedBox(width: 16),

          IconButton(
            tooltip: 'Delete record',
            onPressed: () {
              _confirmDelete(context, record);
            },
            icon: Icon(Icons.delete_outline, color: colors.error),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    ClassificationRecord record,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => ConfirmationDialog(
        title: 'Delete saved classification?',
        icon: Icons.delete_outline,
        content: Text('Delete record #${record.id} from your history?'),
        action: 'Delete record',
        destructive: true,
        onConfirm: () => Navigator.pop(dialogContext, true),
      ),
    );

    if (shouldDelete != true || !context.mounted) {
      return;
    }

    context.read<ClassificationProvider>().removeRecord(record.id);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Classification record deleted.'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  final ClassificationRecord record;

  const _ImagePreview({required this.record});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final imageHeight = constraints.maxWidth < 600 ? 300.0 : 420.0;

        return Container(
          width: double.infinity,
          height: imageHeight,
          decoration: BoxDecoration(
            color: colors.inset,
            borderRadius: BorderRadius.circular(AppRadius.large),
            border: Border.all(
              color: colors.isLight
                  ? colors.outlineVariant
                  : AppColors.borderLight,
              width: 2,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.large - 2),
            child: Image.memory(
              record.imageBytes,
              frameBuilder: skeletonImageFrame,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              errorBuilder: (_, _, _) => const Center(
                child: Text('Photo unavailable. Your assessment is below.'),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EmptyHistoryView extends StatelessWidget {
  const _EmptyHistoryView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: const EmptyState(
            icon: Icons.history_outlined,
            title: 'No saved records',
            message:
                'Saved classification results will appear here. '
                'Open Classify, upload a guso photo and save the result.',
          ),
        ),
      ),
    );
  }
}

/// PostgreSQL-backed records. This supplements the partner's existing
/// current-session History widgets without replacing their layout or styling.
class _SavedRecordsBrowser extends StatefulWidget {
  const _SavedRecordsBrowser({required this.summaries, this.initialId});
  final int? initialId;

  final List<SavedClassificationSummary> summaries;

  @override
  State<_SavedRecordsBrowser> createState() => _SavedRecordsBrowserState();
}

class _SavedRecordsBrowserState extends State<_SavedRecordsBrowser> {
  late int? _selectedId = widget.initialId;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final summaries = widget.summaries;
    if (summaries.isEmpty) return const _EmptyHistoryView();

    final selectedId = summaries.any((s) => s.id == _selectedId)
        ? _selectedId!
        : summaries.first.id;
    final selected = summaries.firstWhere((s) => s.id == selectedId);

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        final list = _RecordList<SavedClassificationSummary>(
          records: summaries,
          selectedId: selectedId.toString(),
          describe: (record) => (
            id: record.id.toString(),
            grade: record.qualityGrade,
            date: record.displayDate,
            name: record.fileName ?? 'Image',
          ),
          compact: !wide,
          onTap: (record) => setState(() => _selectedId = record.id),
        );
        final details = _SavedRecordDetails(
          key: ValueKey(selectedId),
          summary: selected,
          internalScroll: wide,
          onDelete: () => _deleteRecord(selected),
        );
        if (wide) {
          return Row(
            children: [
              SizedBox(width: 280, child: list),
              Container(width: 1, color: colors.panelBorder),
              Expanded(child: details),
            ],
          );
        }
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              list,
              Container(height: 1, color: colors.panelBorder),
              details,
            ],
          ),
        );
      },
    );
  }

  Future<void> _deleteRecord(SavedClassificationSummary summary) async {
    final provider = context.read<ClassificationProvider>();
    if (provider.isDeletingClassification(summary.id)) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => ConfirmationDialog(
        title: 'Delete saved classification?',
        icon: Icons.delete_outline,
        content: Text(
          'Delete record #${summary.id} and its original image permanently? This cannot be undone.',
        ),
        action: 'Delete record',
        destructive: true,
        onConfirm: () => Navigator.pop(dialogContext, true),
      ),
    );
    if (!mounted || confirmed != true) return;
    try {
      await provider.deleteSavedClassification(summary.id);
      if (!mounted) return;
      if (_selectedId == summary.id) setState(() => _selectedId = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved classification deleted.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not confirm deletion of record #${summary.id}. Refresh History to check.',
          ),
          action: SnackBarAction(
            label: 'Refresh',
            onPressed: () {
              if (mounted) provider.retryHistory();
            },
          ),
        ),
      );
    }
  }
}

typedef _RecordLabel = ({String id, String grade, String date, String name});

class _RecordList<T> extends StatelessWidget {
  const _RecordList({
    required this.records,
    required this.selectedId,
    required this.compact,
    required this.describe,
    required this.onTap,
  });
  final List<T> records;
  final String selectedId;
  final bool compact;
  final _RecordLabel Function(T) describe;
  final ValueChanged<T> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tiles = ListView.separated(
      primary: false,
      scrollDirection: compact ? Axis.horizontal : Axis.vertical,
      itemCount: records.length,
      padding: const EdgeInsets.all(12),
      separatorBuilder: (_, _) => const SizedBox.square(dimension: 10),
      itemBuilder: (context, index) {
        final record = describe(records[index]);
        final selected = record.id == selectedId;
        final shape = RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          side: BorderSide(color: selected ? colors.primary : colors.separator),
        );
        return SizedBox(
          width: compact ? 230 : null,
          child: Semantics(
            selected: selected,
            button: true,
            child: Material(
              color: selected
                  ? colors.workspaceSelection
                  : colors.isLight
                  ? colors.surface
                  : colors.inset,
              shape: shape,
              child: InkWell(
                customBorder: shape,
                hoverColor: colors.primary.withValues(alpha: .095),
                onTap: () => onTap(records[index]),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            selected
                                ? Icons.check_circle_outline
                                : Icons.image_outlined,
                            size: 19,
                            color: selected
                                ? colors.primary
                                : colors.description,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              record.grade,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colors.heading,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            '#${record.id}',
                            style: TextStyle(
                              color: colors.description,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Tooltip(
                        message: record.name,
                        child: Text(
                          record.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: colors.heading, fontSize: 13),
                        ),
                      ),
                      Text(
                        record.date,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.description,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    return ColoredBox(
      color: colors.inset.withValues(alpha: .8),
      child: Column(
        mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Saved records',
                    style: TextStyle(
                      fontSize: 19,
                      color: colors.heading,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  '${records.length}',
                  style: TextStyle(
                    fontSize: 16,
                    color: colors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          if (compact)
            SizedBox(
              height: 60 + MediaQuery.textScalerOf(context).scale(62),
              child: tiles,
            )
          else
            Expanded(child: tiles),
        ],
      ),
    );
  }
}

class _SavedRecordDetails extends StatelessWidget {
  const _SavedRecordDetails({
    super.key,
    required this.summary,
    required this.internalScroll,
    required this.onDelete,
  });

  final SavedClassificationSummary summary;
  final bool internalScroll;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final provider = context.watch<ClassificationProvider>();
    final deleting = provider.isDeletingClassification(summary.id);
    final body = Padding(
      padding: internalScroll
          ? const EdgeInsets.only(left: 24)
          : const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Saved classification #${summary.id}',
                      style: TextStyle(
                        color: colors.heading,
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Classified ${summary.displayDate}',
                      style: TextStyle(color: colors.description),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Refresh saved history',
                onPressed: provider.isLoadingHistory
                    ? null
                    : () => context
                          .read<ClassificationProvider>()
                          .loadSavedHistory(),
                icon: provider.isLoadingHistory
                    ? const BusyIcon()
                    : const Icon(Icons.refresh),
                color: colors.primary,
              ),
              IconButton(
                tooltip: 'Delete saved classification',
                onPressed: deleting ? null : onDelete,
                icon: deleting
                    ? const BusyIcon()
                    : const Icon(Icons.delete_outline),
                color: colors.error,
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (summary.hasImage)
            _SavedOriginalImage(classificationId: summary.id)
          else
            Row(
              children: [
                Icon(
                  Icons.hide_image_outlined,
                  color: colors.description,
                  size: 20,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'No stored image is available.',
                    style: TextStyle(color: colors.description),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 20),
          ClassificationReport.saved(summary),
        ],
      ),
    );
    return internalScroll ? SingleChildScrollView(child: body) : body;
  }
}

class _SavedOriginalImage extends StatefulWidget {
  const _SavedOriginalImage({required this.classificationId});
  final int classificationId;

  @override
  State<_SavedOriginalImage> createState() => _SavedOriginalImageState();
}

class _SavedOriginalImageState extends State<_SavedOriginalImage> {
  late Future<Uint8List> _imageFuture;

  Widget _unavailable() => Center(
    child: SingleChildScrollView(
      child: StatusBanner(
        kind: StatusKind.warning,
        icon: Icons.hide_image_outlined,
        title: 'Saved photo unavailable',
        message: 'You can still review the assessment below.',
        actionLabel: 'Retry image',
        onAction: () => setState(_load),
      ),
    ),
  );

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant _SavedOriginalImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.classificationId != widget.classificationId) _load();
  }

  void _load() {
    _imageFuture = const HistoryService().fetchSavedImage(
      widget.classificationId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return FutureBuilder<Uint8List>(
      future: _imageFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Semantics(
            label: 'Loading saved photo',
            child: SkeletonBox(
              width: double.infinity,
              height: 370,
              borderRadius: AppRadius.large,
            ),
          );
        }
        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return _unavailable();
        }
        return Container(
          width: double.infinity,
          height: 370,
          decoration: BoxDecoration(
            color: colors.inset,
            borderRadius: BorderRadius.circular(AppRadius.large),
            border: Border.all(
              color: colors.isLight
                  ? colors.outlineVariant
                  : AppColors.borderLight,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.large),
            child: Image.memory(
              snapshot.data!,
              frameBuilder: skeletonImageFrame,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => _unavailable(),
            ),
          ),
        );
      },
    );
  }
}
