import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'landing_light.dart';
import 'landing_background.dart';
import 'landing_device_preview.dart';

class LandingHero extends StatelessWidget {
  const LandingHero({
    super.key,
    required this.desktopBreakpoint,
    required this.mobileBreakpoint,
    required this.maxContentWidth,
    required this.onGetStartedPressed,
    required this.onExploreGuidePressed,
  });

  final double desktopBreakpoint;
  final double mobileBreakpoint;
  final double maxContentWidth;

  final VoidCallback onGetStartedPressed;
  final VoidCallback onExploreGuidePressed;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isDesktop = width >= desktopBreakpoint;
        final isMobile = width < mobileBreakpoint;

        final horizontalPadding = isDesktop
            ? 64.0
            : isMobile
            ? 20.0
            : 36.0;

        final verticalPadding = isMobile ? 40.0 : 56.0;

        return SizedBox(
          width: double.infinity,
          child: LandingBackground(
            lightGradient: LandingLight.hero,
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxContentWidth),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    verticalPadding,
                    horizontalPadding,
                    isMobile ? 48 : 72,
                  ),
                  child: isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              flex: 11,
                              child: _HeroContent(
                                onGetStartedPressed: onGetStartedPressed,
                                onExploreGuidePressed: onExploreGuidePressed,
                              ),
                            ),
                            const SizedBox(width: 56),
                            Expanded(
                              flex: 9,
                              child: const SizedBox(
                                height: 460,
                                child: LandingDevicePreview(),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _HeroContent(
                              onGetStartedPressed: onGetStartedPressed,
                              onExploreGuidePressed: onExploreGuidePressed,
                            ),
                            SizedBox(height: isMobile ? 48 : 64),
                            SizedBox(
                              height: isMobile ? 280 : 460,
                              child: const LandingDevicePreview(),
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
  }
}

class _HeroContent extends StatelessWidget {
  const _HeroContent({
    required this.onGetStartedPressed,
    required this.onExploreGuidePressed,
  });

  final VoidCallback onGetStartedPressed;
  final VoidCallback onExploreGuidePressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final headlineSize = (constraints.maxWidth / 10.9).clamp(34.0, 64.0);
        final buttonStyle = ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(0, 50)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.eco_outlined, size: 21, color: colors.primary),
                SizedBox(width: 9),
                Flexible(
                  child: Text(
                    'AI-powered seaweed assessment',
                    style: TextStyle(
                      color: colors.isLight ? colors.primary : colors.description,
                      fontSize: 16,
                      fontWeight: colors.isLight ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: 'Know Your Guso.\n'),
                  TextSpan(
                    text: 'Understand Its Quality.',
                    style: TextStyle(color: colors.primary),
                  ),
                ],
              ),
              style: TextStyle(
                color: colors.heading,
                fontSize: headlineSize,
                height: 1.1,
                fontWeight: FontWeight.w800,
                letterSpacing: -headlineSize * 0.035,
              ),
            ),
            const SizedBox(height: 22),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 530),
              child: Text(
                'Upload a photo of your guso to check its visible quality. Review the grade, color, and texture, then save the result for later.',
                style: TextStyle(
                  color: colors.description,
                  fontSize: 18,
                  height: 1.6,
                ),
              ),
            ),
            const SizedBox(height: 32),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  onPressed: onGetStartedPressed,
                  style: buttonStyle.copyWith(
                    backgroundColor: WidgetStatePropertyAll(colors.primary),
                    foregroundColor: WidgetStatePropertyAll(colors.buttonInk),
                    overlayColor: WidgetStateProperty.resolveWith(
                      (states) =>
                          states.contains(WidgetState.hovered) ||
                              states.contains(WidgetState.focused)
                          ? (colors.isLight ? Colors.black12 : Colors.white24)
                          : null,
                    ),
                  ),
                  label: const Text('Get started'),
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 19),
                ),
                OutlinedButton.icon(
                  onPressed: onExploreGuidePressed,
                  style: buttonStyle.copyWith(
                    foregroundColor: WidgetStatePropertyAll(colors.heading),
                    side: WidgetStatePropertyAll(
                      BorderSide(
                        color: colors.isLight ? colors.primary : Colors.white38,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.menu_book_outlined, size: 19),
                  label: const Text('Explore seaweed guide'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
