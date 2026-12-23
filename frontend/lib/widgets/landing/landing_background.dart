import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'landing_light.dart';

class LandingBackground extends StatelessWidget {
  const LandingBackground({super.key, required this.child, this.lightGradient});
  const LandingBackground.workspace({super.key, required this.child})
    : lightGradient = LandingLight.hero;

  final Widget child;
  final List<Color>? lightGradient;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: Theme.of(context).brightness == Brightness.light
              ? lightGradient ?? Theme.of(context).colorScheme.mintBackground
              : const [Color(0xFF061A06), Color(0xFF0B300B), Color(0xFF051505)],
          stops: const [0.0, 0.52, 1.0],
        ),
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(child: _HeroBackgroundDecoration()),
          ),
          child,
        ],
      ),
    );
  }
}

class _HeroBackgroundDecoration extends StatelessWidget {
  const _HeroBackgroundDecoration();

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).brightness == Brightness.light
        ? Theme.of(context).colorScheme.primary
        : AppColors.primary;
    return Stack(
      children: [
        Positioned(
          left: -230,
          top: -190,
          child: Container(
            width: 560,
            height: 560,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.035),
            ),
          ),
        ),
        Positioned(
          right: -280,
          bottom: -290,
          child: Container(
            width: 700,
            height: 700,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.045),
            ),
          ),
        ),
        Positioned(
          left: 70,
          bottom: -70,
          child: Transform.rotate(
            angle: -0.48,
            child: Icon(
              Icons.eco_rounded,
              size: 240,
              color: accent.withValues(alpha: 0.028),
            ),
          ),
        ),
        Positioned(
          right: 90,
          top: 70,
          child: Transform.rotate(
            angle: 0.34,
            child: Icon(
              Icons.eco_rounded,
              size: 270,
              color: accent.withValues(alpha: 0.022),
            ),
          ),
        ),
        Positioned(
          right: 150,
          top: -115,
          child: Transform.rotate(
            angle: -0.18,
            child: Container(
              width: 560,
              height: 160,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: accent.withValues(alpha: 0.045)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
