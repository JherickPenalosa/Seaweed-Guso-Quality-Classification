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
                child: Center(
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
              ),
            ),
          ),
      ],
    );
  }
}
