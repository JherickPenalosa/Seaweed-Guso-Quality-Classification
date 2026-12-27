import 'package:flutter/material.dart';

import '../../app/theme.dart';

class AnalyzingOverlay extends StatelessWidget {
  final Widget child;
  final bool isAnalyzing;

  const AnalyzingOverlay({
    super.key,
    required this.child,
    required this.isAnalyzing,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Stack(
      children: [
        child,

        if (isAnalyzing)
          Positioned.fill(
            child: Semantics(
              liveRegion: true,
              label: 'Analyzing your photo',
              excludeSemantics: true,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.canvas.withValues(alpha: 0.76),
                  borderRadius: BorderRadius.circular(AppRadius.large),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (!MediaQuery.disableAnimationsOf(context))
                      Positioned.fill(
                        left: 16,
                        right: 16,
                        top: 12,
                        bottom: 12,
                        child: _ScanLine(color: colors.primary),
                      ),
                    Center(
                      child: SingleChildScrollView(
                        primary: false,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox.square(
                              dimension: 64,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  CircleAvatar(
                                    radius: 27,
                                    backgroundColor: colors.selection,
                                    child: Icon(
                                      Icons.eco_outlined,
                                      color: colors.primary,
                                      size: 30,
                                    ),
                                  ),
                                  if (!MediaQuery.disableAnimationsOf(context))
                                    Positioned.fill(
                                      child: CircularProgressIndicator(
                                        strokeWidth: 3,
                                        strokeCap: StrokeCap.round,
                                        backgroundColor: Colors.white24,
                                        color: colors.primary,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'Analyzing your photo',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: colors.heading,
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Your result will appear below.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: colors.description,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Decorative motion only. The API does not expose a completion percentage.
class _ScanLine extends StatefulWidget {
  const _ScanLine({required this.color});
  final Color color;

  @override
  State<_ScanLine> createState() => _ScanLineState();
}

class _ScanLineState extends State<_ScanLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color;
    return AlignTransition(
      alignment: AlignmentTween(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).chain(CurveTween(curve: Curves.easeInOut)).animate(_motion),
      child: Container(
        height: 2,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              color.withValues(alpha: 0),
              color,
              color.withValues(alpha: .08),
              color.withValues(alpha: .08),
              color,
              color.withValues(alpha: 0),
            ],
            stops: const [0, .14, .36, .64, .86, 1],
          ),
        ),
      ),
    );
  }
}
