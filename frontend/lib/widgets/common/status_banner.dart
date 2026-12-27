import 'package:flutter/material.dart';

import '../../app/theme.dart';

enum StatusKind { success, info, warning, error, offline }

/// Presentation only. The calling screen owns retries and dismissal.
class StatusBanner extends StatelessWidget {
  const StatusBanner({
    super.key,
    required this.kind,
    required this.message,
    this.title,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
  });

  final StatusKind kind;
  final String message;
  final String? title, actionLabel;
  final IconData? icon;
  final VoidCallback? onAction, onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (accent, symbol) = switch (kind) {
      StatusKind.success => (
        colors.primary,
        Icons.check_circle_outline_rounded,
      ),
      StatusKind.info => (
        colors.isLight ? const Color(0xff175593) : const Color(0xff94ceff),
        Icons.info_outline_rounded,
      ),
      StatusKind.warning => (colors.caution, Icons.warning_amber_rounded),
      StatusKind.error => (colors.error, Icons.error_outline),
      StatusKind.offline => (colors.caution, Icons.wifi_off_rounded),
    };
    final content = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon ?? symbol, color: accent, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: TextStyle(
                      color: colors.heading,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  message,
                  style: TextStyle(
                    color: title == null ? colors.heading : colors.description,
                    fontSize: 14,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (onDismiss != null)
          IconButton(
            tooltip: 'Dismiss',
            onPressed: onDismiss,
            icon: Icon(Icons.close, size: 18, color: colors.description),
          ),
      ],
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          accent.withValues(alpha: colors.isLight ? .05 : .09),
          colors.surface,
        ),
        border: Border.all(color: accent.withValues(alpha: .55)),
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: LayoutBuilder(
        builder: (context, bounds) {
          if (onAction == null || actionLabel == null) return content;
          final action = OutlinedButton(
            onPressed: onAction,
            style: OutlinedButton.styleFrom(
              foregroundColor: accent,
              side: BorderSide(color: accent),
            ),
            child: Text(actionLabel!, textAlign: TextAlign.center),
          );
          if (bounds.maxWidth < 520 ||
              MediaQuery.textScalerOf(context).scale(14) > 20) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [content, const SizedBox(height: 12), action],
            );
          }
          return Row(
            children: [
              Expanded(child: content),
              const SizedBox(width: 16),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: bounds.maxWidth * .4),
                child: action,
              ),
            ],
          );
        },
      ),
    );
  }
}
