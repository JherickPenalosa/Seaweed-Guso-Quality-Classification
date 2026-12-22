import 'package:flutter/material.dart';

import '../../app/theme.dart';

class ConfirmationDialog extends StatelessWidget {
  const ConfirmationDialog({
    super.key,
    required this.title,
    required this.icon,
    required this.content,
    required this.action,
    required this.onConfirm,
    this.destructive = false,
  });

  final String title;
  final IconData icon;
  final Widget content;
  final String action;
  final VoidCallback? onConfirm;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent = destructive
        ? (colors.isLight ? colors.error : const Color(0xFFFF9696))
        : colors.primary;
    return AlertDialog(
      backgroundColor: colors.isLight ? colors.surface : AppColors.surfaceDark,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.large),
        side: BorderSide(color: accent.withValues(alpha: .4)),
      ),
      scrollable: true,
      title: Row(
        children: [
          Icon(icon, color: accent),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: colors.heading,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      contentTextStyle: TextStyle(
        color: colors.description,
        fontSize: 15,
        height: 1.5,
      ),
      content: SizedBox(width: 420, child: content),
      actionsOverflowButtonSpacing: 8,
      actions: [
        TextButton(
          style: TextButton.styleFrom(foregroundColor: colors.description),
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: onConfirm,
          style: FilledButton.styleFrom(
            foregroundColor: destructive || colors.isLight
                ? Colors.white
                : AppColors.background,
            backgroundColor: destructive
                ? const Color(0xFFAC3039)
                : colors.primary,
            disabledForegroundColor: colors.description,
            disabledBackgroundColor: colors.separator,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(action),
        ),
      ],
    );
  }
}
