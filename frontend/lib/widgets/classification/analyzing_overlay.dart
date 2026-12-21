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
                  color: AppColors.background.withValues(alpha: 0.76),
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
                              const CircleAvatar(
                                radius: 27,
                                backgroundColor: AppColors.primaryDark,
                                child: Icon(
                                  Icons.eco_outlined,
                                  color: AppColors.primary,
                                  size: 30,
                                ),
                              ),
                              if (!MediaQuery.disableAnimationsOf(context))
                                const Positioned.fill(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 3,
                                    strokeCap: StrokeCap.round,
                                    backgroundColor: Colors.white24,
                                    color: AppColors.primary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Analyzing your photo',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Your result will appear below.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textSecondary,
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
