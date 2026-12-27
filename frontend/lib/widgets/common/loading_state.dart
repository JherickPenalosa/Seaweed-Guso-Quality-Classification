import 'package:flutter/material.dart';

import '../../app/theme.dart';

class LoadingState extends StatelessWidget {
  const LoadingState({
    super.key,
    this.title = 'Loading...',
    this.message,
    this.compact = false,
    this.progress,
  }) : assert(progress == null || (progress >= 0 && progress <= 1));

  final String title;
  final String? message;
  final bool compact;

  /// Fraction completed, or null when the duration is unknown.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final size = compact ? 20.0 : 34.0;
    final indicator = ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: reduced && progress == null
            ? Icon(
                Icons.hourglass_empty_rounded,
                size: size,
                color: colors.primary,
              )
            : CircularProgressIndicator(
                value: progress,
                color: colors.primary,
                strokeWidth: compact ? 2.5 : 3,
              ),
      ),
    );
    final label = Text(
      progress == null ? title : '$title ${(progress! * 100).round()}%',
      textAlign: compact ? TextAlign.start : TextAlign.center,
      style: TextStyle(
        color: colors.heading,
        fontSize: compact ? 14 : 16,
        fontWeight: FontWeight.w600,
      ),
    );
    return Semantics(
      liveRegion: true,
      child: compact
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  indicator,
                  const SizedBox(width: 12),
                  Flexible(child: label),
                ],
              ),
            )
          : Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              decoration: BoxDecoration(
                color: colors.inset,
                borderRadius: BorderRadius.circular(AppRadius.medium),
                border: Border.all(color: colors.panelBorder),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  indicator,
                  const SizedBox(height: 18),
                  label,
                  if (message != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      message!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.description, height: 1.45),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

class BusyIcon extends StatelessWidget {
  const BusyIcon({super.key});
  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return const Icon(Icons.hourglass_empty_rounded, size: 18);
    }
    return SizedBox.square(
      dimension: 18,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: DefaultTextStyle.of(context).style.color,
      ),
    );
  }
}
