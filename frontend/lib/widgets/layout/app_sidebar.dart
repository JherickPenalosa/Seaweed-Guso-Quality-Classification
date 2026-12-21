import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../models/classification_record.dart';
import '../../providers/classification_provider.dart';
import '../../services/auth_service.dart';
import '../../screens/landing/landing_screen.dart';
import '../common/confirmation_dialog.dart';
import '../common/guso_logo.dart';

class AppSidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onMenuSelected;
  final ValueChanged<int?> onRecordSelected;

  const AppSidebar({
    super.key,
    required this.selectedIndex,
    required this.onMenuSelected,
    required this.onRecordSelected,
  });

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => ConfirmationDialog(
        title: 'Log out of gUSo?',
        icon: Icons.logout_rounded,
        content: Text(
          'You will return to the login page. Your saved classifications will stay in your account.',
        ),
        action: 'Log out',
        destructive: false,
        onConfirm: () => Navigator.pop(dialogContext, true),
      ),
    );

    if (confirmed != true || !context.mounted) return;

    // Preserve PostgreSQL records while removing all browser session data.
    try {
      await const AuthService().logout();
      if (!context.mounted) return;
      context.read<ClassificationProvider>().clearHistory();

      // Remove the authenticated page from the back stack: the Back button
      // must not reopen the dashboard after logging out.
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => const LandingScreen(initialPath: '/login'),
        ),
        (route) => false,
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not complete logout. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final classificationProvider = context.watch<ClassificationProvider>();

    // Full records (including images) remain available within this session.
    final records = classificationProvider.records;
    final fullRecordIds = records.map((record) => record.id).toSet();

    // Database-backed summaries survive browser refresh. Exclude entries
    // whose full record is already in the list to avoid duplicates.
    final savedSummaries = classificationProvider.savedSummaries
        .where((summary) => !fullRecordIds.contains(summary.id.toString()))
        .toList(growable: false);
    final savedCount = records.length + savedSummaries.length;

    final sidebar = Container(
      width: 280,
      decoration: const BoxDecoration(
        color: Color(0xFF041304),
        border: Border(right: BorderSide(color: Color(0x267BDF50))),
      ),
      child: Column(
        children: [
          const SizedBox(height: 20),

          const Center(child: GusoLogo()),
          const SizedBox(height: 16),

          // User / Profile section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.medium),
                border: Border.all(color: const Color(0x407BDF50)),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.primaryDark,
                    child: Icon(
                      Icons.person,
                      color: AppColors.primary,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: ValueListenableBuilder<String?>(
                      valueListenable: AuthService.displayNameListenable,
                      builder: (context, fullName, _) {
                        final displayName =
                            (fullName == null || fullName.trim().isEmpty)
                            ? 'Account'
                            : fullName;

                        return Text(
                          displayName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 22),

          // Features section
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 22),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Workspace',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          _SidebarItem(
            icon: Icons.image_search_outlined,
            label: 'Classify',
            isSelected: selectedIndex == 0,
            onTap: () => onMenuSelected(0),
          ),

          _SidebarItem(
            icon: Icons.menu_book_outlined,
            label: 'Seaweed Guide',
            isSelected: selectedIndex == 1,
            onTap: () => onMenuSelected(1),
          ),

          _SidebarItem(
            icon: Icons.history,
            label: 'History',
            isSelected: selectedIndex == 2,
            onTap: () => onMenuSelected(2),
          ),

          if (selectedIndex == 2)
            const Spacer()
          else ...[
            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Saved records',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  if (savedCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryDark,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        savedCount.toString(),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Show current-session full records and saved database summaries.
            Expanded(
              child: savedCount == 0
                  ? classificationProvider.isLoadingHistory
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                              strokeWidth: 2,
                            ),
                          )
                        : classificationProvider.historyError != null
                        ? const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 22),
                            child: Text(
                              'Unable to load saved records. Open History to retry.',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 13,
                              ),
                            ),
                          )
                        : const _EmptyHistory()
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      itemCount: savedCount,
                      separatorBuilder: (_, _) => const SizedBox(height: 6),
                      itemBuilder: (context, index) {
                        if (index < records.length) {
                          final record = records[index];
                          final isSelected =
                              classificationProvider.selectedRecord?.id ==
                              record.id;

                          return _HistoryRecordItem(
                            record: record,
                            isSelected: isSelected,
                            onTap: () {
                              context
                                  .read<ClassificationProvider>()
                                  .selectRecord(record);
                              onRecordSelected(int.tryParse(record.id));
                            },
                          );
                        }

                        final summary = savedSummaries[index - records.length];
                        return _HistorySummaryItem(
                          summary: summary,
                          onTap: () => onRecordSelected(summary.id),
                        );
                      },
                    ),
            ),
          ],
          // Settings
          _SidebarItem(
            icon: Icons.settings_outlined,
            label: 'Settings',
            isSelected: selectedIndex == 3,
            onTap: () => onMenuSelected(3),
          ),

          _SidebarItem(
            icon: Icons.logout_rounded,
            label: 'Log out',
            isSelected: false,
            onTap: () => _confirmLogout(context),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final minHeight =
            664.0 * MediaQuery.textScalerOf(context).scale(14) / 14;
        if (constraints.maxHeight >= minHeight) return sidebar;
        return SingleChildScrollView(
          primary: false,
          child: SizedBox(height: minHeight, child: sidebar),
        );
      },
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Semantics(
        selected: isSelected,
        child: Material(
          color: isSelected ? AppColors.primaryDark : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.medium),
          child: InkWell(
            onTap: onTap,
            hoverColor: const Color(0x147BDF50),
            borderRadius: BorderRadius.circular(AppRadius.medium),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: 22,
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),

                  const SizedBox(width: 14),

                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        fontSize: 15,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  if (isSelected)
                    const Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: AppColors.primary,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 22),
      child: Align(
        alignment: Alignment.topLeft,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.folder_open_outlined,
              size: 18,
              color: AppColors.textMuted,
            ),

            SizedBox(width: 10),

            Expanded(
              child: Text(
                'No saved records yet',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryRecordItem extends StatelessWidget {
  final ClassificationRecord record;
  final bool isSelected;
  final VoidCallback onTap;

  const _HistoryRecordItem({
    required this.record,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.primaryDark : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.small),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.small),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.small),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.disabled,
                  ),
                ),
                child: const Icon(
                  Icons.image_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.displayTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isSelected
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      record.displayDate,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// PostgreSQL currently returns saved-record summaries without image bytes.
// Display only the verified data; do not create placeholder full results.
class _HistorySummaryItem extends StatelessWidget {
  final SavedClassificationSummary summary;
  final VoidCallback onTap;

  const _HistorySummaryItem({required this.summary, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.small),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.small),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.small),
                  border: Border.all(color: AppColors.disabled),
                ),
                child: const Icon(
                  Icons.history_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summary.qualityGrade,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${summary.displayDate} · #${summary.id}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
