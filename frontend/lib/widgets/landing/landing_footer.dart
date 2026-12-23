import 'package:flutter/material.dart';

import '../../app/theme.dart';

class LandingFooter extends StatelessWidget {
  const LandingFooter({
    super.key,
    required this.desktopBreakpoint,
    required this.mobileBreakpoint,
    required this.maxContentWidth,
    required this.onHomePressed,
    required this.onAboutPressed,
    required this.onHowItWorksPressed,
    required this.onSeaweedGuidePressed,
    required this.onGetStartedPressed,
  });

  final double desktopBreakpoint;
  final double mobileBreakpoint;
  final double maxContentWidth;

  final VoidCallback onHomePressed;
  final VoidCallback onAboutPressed;
  final VoidCallback onHowItWorksPressed;
  final VoidCallback onSeaweedGuidePressed;
  final VoidCallback onGetStartedPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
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

        final verticalPadding = isMobile ? 32.0 : 44.0;

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: colors.isLight ? const Color(0xFFE2F3E8) : AppColors.sidebar,
            border: Border(top: BorderSide(color: colors.panelBorder)),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxContentWidth),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  verticalPadding,
                  horizontalPadding,
                  24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    isDesktop
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Expanded(flex: 5, child: _FooterBrand()),
                              const SizedBox(width: 56),
                              Expanded(
                                flex: 3,
                                child: _FooterLinks(
                                  onHomePressed: onHomePressed,
                                  onAboutPressed: onAboutPressed,
                                  onHowItWorksPressed: onHowItWorksPressed,
                                  onSeaweedGuidePressed: onSeaweedGuidePressed,
                                ),
                              ),
                              const SizedBox(width: 56),
                              Expanded(
                                flex: 4,
                                child: _FooterAction(
                                  onGetStartedPressed: onGetStartedPressed,
                                ),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FooterBrand(),
                              const SizedBox(height: 26),
                              _FooterLinks(
                                direction: Axis.horizontal,
                                onHomePressed: onHomePressed,
                                onAboutPressed: onAboutPressed,
                                onHowItWorksPressed: onHowItWorksPressed,
                                onSeaweedGuidePressed: onSeaweedGuidePressed,
                              ),
                              const SizedBox(height: 26),
                              _FooterAction(
                                onGetStartedPressed: onGetStartedPressed,
                              ),
                            ],
                          ),

                    const SizedBox(height: 28),

                    Divider(
                      height: 1,
                      color: colors.isLight
                          ? colors.panelBorder
                          : Colors.white24,
                    ),

                    const SizedBox(height: 20),

                    LandingFooterBottom(isMobile: isMobile),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FooterBrand extends StatelessWidget {
  const _FooterBrand();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _FooterLogo(),

        const SizedBox(height: 12),

        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Text(
            'Assess guso quality from a photo and explore seaweed varieties in English, Filipino, or Bisaya.',
            style: TextStyle(
              color: colors.description,
              fontSize: 14,
              height: 1.7,
            ),
          ),
        ),
      ],
    );
  }
}

class _FooterLogo extends StatelessWidget {
  const _FooterLogo();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: 'g',
            style: TextStyle(
              color: colors.heading,
              fontSize: 34,
              fontWeight: FontWeight.w800,
              letterSpacing: -2,
            ),
          ),
          TextSpan(
            text: 'US',
            style: TextStyle(
              color: colors.primary,
              fontSize: 34,
              fontWeight: FontWeight.w800,
              letterSpacing: -2,
            ),
          ),
          TextSpan(
            text: 'o',
            style: TextStyle(
              color: colors.heading,
              fontSize: 34,
              fontWeight: FontWeight.w800,
              letterSpacing: -2,
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterLinks extends StatelessWidget {
  final Axis direction;
  const _FooterLinks({
    this.direction = Axis.vertical,
    required this.onHomePressed,
    required this.onAboutPressed,
    required this.onHowItWorksPressed,
    required this.onSeaweedGuidePressed,
  });

  final VoidCallback onHomePressed;
  final VoidCallback onAboutPressed;
  final VoidCallback onHowItWorksPressed;
  final VoidCallback onSeaweedGuidePressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Links',
          style: TextStyle(
            color: colors.heading,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          direction: direction,
          spacing: 0,
          runSpacing: 4,
          children: [
            _FooterLink(label: 'Home', onPressed: onHomePressed),
            _FooterLink(label: 'About', onPressed: onAboutPressed),
            _FooterLink(label: 'How It Works', onPressed: onHowItWorksPressed),
            _FooterLink(
              label: 'Seaweed Guide',
              onPressed: onSeaweedGuidePressed,
            ),
          ],
        ),
      ],
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return TextButton(
      onPressed: onPressed,
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.focused)
              ? colors.primary
              : colors.description,
        ),
        minimumSize: const WidgetStatePropertyAll(Size(0, 36)),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: const WidgetStatePropertyAll(
          EdgeInsets.only(right: 16, top: 6, bottom: 6),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
      ),
      child: Text(label, style: const TextStyle(fontSize: 15)),
    );
  }
}

class _FooterAction extends StatelessWidget {
  const _FooterAction({required this.onGetStartedPressed});

  final VoidCallback onGetStartedPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: colors.primary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ready to assess your guso?',
            style: TextStyle(
              color: colors.heading,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            'Create an account to classify photos and save your results.',
            style: TextStyle(
              color: colors.description,
              fontSize: 14,
              height: 1.6,
            ),
          ),

          const SizedBox(height: 20),

          FilledButton.icon(
            onPressed: onGetStartedPressed,
            style: FilledButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.buttonInk,
              minimumSize: const Size(0, 48),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_forward_rounded, size: 19),
            label: const Text('Get started'),
          ),
        ],
      ),
    );
  }
}

class LandingFooterBottom extends StatelessWidget {
  const LandingFooterBottom({super.key, required this.isMobile});

  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final copyright = Text(
      '© ${DateTime.now().year} gUSo. All rights reserved.',
      style: TextStyle(color: colors.description, fontSize: 13),
    );

    final projectNote = Text(
      'Seaweed Quality Classification & Guide',
      style: TextStyle(color: colors.description, fontSize: 13),
    );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [copyright, const SizedBox(height: 8), projectNote],
      );
    }

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 20,
      runSpacing: 8,
      children: [copyright, projectNote],
    );
  }
}
