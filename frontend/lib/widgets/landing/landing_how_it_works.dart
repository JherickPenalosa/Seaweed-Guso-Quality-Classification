import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'landing_light.dart';

class LandingHowItWorks extends StatelessWidget {
  const LandingHowItWorks({
    super.key,
    required this.desktopBreakpoint,
    required this.mobileBreakpoint,
    required this.maxContentWidth,
  });

  final double desktopBreakpoint;
  final double mobileBreakpoint;
  final double maxContentWidth;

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

        final verticalPadding = isMobile ? 76.0 : 100.0;

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors.isLight
                  ? LandingLight.steps
                  : const [
                      Color(0xFF061A06),
                      Color(0xFF0B300B),
                      Color(0xFF051505),
                    ],
              stops: [0.0, 0.50, 1.0],
            ),
          ),
          child: Stack(
            children: [
              const Positioned.fill(
                child: IgnorePointer(child: _HowItWorksBackground()),
              ),

              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxContentWidth),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: verticalPadding,
                    ),
                    child: Column(
                      children: [
                        const _SectionHeader(),

                        SizedBox(height: isMobile ? 36 : 48),

                        _ProcessLayout(
                          isDesktop: isDesktop,
                          isMobile: isMobile,
                        ),

                        SizedBox(height: isMobile ? 34 : 46),

                        _WorkflowStrip(isMobile: isMobile),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: colors.inset.withValues(alpha: 0.82),
            borderRadius: BorderRadius.circular(AppRadius.extraLarge),
            border: Border.all(color: colors.primary.withValues(alpha: 0.75)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.account_tree_outlined,
                color: colors.primary,
                size: 18,
              ),
              SizedBox(width: 8),
              Text(
                'HOW IT WORKS',
                style: TextStyle(
                  color: colors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.95,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: 'From Image to '),
              TextSpan(
                text: 'Guso',
                style: TextStyle(color: colors.primary),
              ),
              TextSpan(text: ' Quality Assessment'),
            ],
          ),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colors.heading,
            fontSize: 44,
            height: 1.08,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.1,
          ),
        ),

        const SizedBox(height: 18),

        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Text(
            'Assess your guso in four steps, from uploading a photo '
            'to saving your results.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.description,
              fontSize: 17,
              height: 1.7,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProcessLayout extends StatelessWidget {
  const _ProcessLayout({required this.isDesktop, required this.isMobile});

  final bool isDesktop;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final steps = [
      const _ProcessStep(
        number: '01',
        icon: Icons.upload_file_outlined,
        title: 'Upload Image',
        description:
            'Choose a clear, well-lit photo of the guso you want to assess.',
      ),
      const _ProcessStep(
        number: '02',
        icon: Icons.image_search_outlined,
        title: 'AI Analysis',
        description: 'gUSo checks for seaweed in your photo and assesses its visible quality.',
      ),
      const _ProcessStep(
        number: '03',
        icon: Icons.bar_chart_rounded,
        title: 'Review Results',
        description:
            'Review the predicted grade, confidence score, and visible traits.',
      ),
      const _ProcessStep(
        number: '04',
        icon: Icons.bookmark_border_rounded,
        title: 'Save or Continue',
        description:
            'Save your result to History or upload another photo to assess.',
      ),
    ];

    if (isMobile) {
      return Column(
        children: [
          for (int index = 0; index < steps.length; index++) ...[
            steps[index],
            if (index < steps.length - 1) ...[
              const SizedBox(height: 14),
              const _VerticalConnector(),
              const SizedBox(height: 14),
            ],
          ],
        ],
      );
    }

    final columns = isDesktop ? 4 : 2;
    return Column(
      spacing: 22,
      children: [
        for (var start = 0; start < steps.length; start += columns)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = start; i < start + columns; i++) ...[
                  if (i > start) const _HorizontalConnector(),
                  Expanded(child: steps[i]),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _ProcessStep extends StatefulWidget {
  const _ProcessStep({
    required this.number,
    required this.icon,
    required this.title,
    required this.description,
  });

  final String number;
  final IconData icon;
  final String title;
  final String description;

  @override
  State<_ProcessStep> createState() => _ProcessStepState();
}

class _ProcessStepState extends State<_ProcessStep> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return MouseRegion(
      onEnter: (_) {
        setState(() {
          _hovered = true;
        });
      },
      onExit: (_) {
        setState(() {
          _hovered = false;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        transform: Matrix4.translationValues(0, _hovered ? -4 : 0, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.large),
          border: Border.all(
            color: _hovered
                ? colors.primary.withValues(alpha: 0.95)
                : colors.isLight
                ? LandingLight.border
                : colors.primary.withValues(alpha: 0.48),
            width: _hovered ? 1.5 : 1.1,
          ),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _hovered
                ? colors.isLight
                      ? LandingLight.hoverPanel
                      : const [Color(0xFF16480F), Color(0xFF0B2C08)]
                : colors.isLight
                ? LandingLight.panel
                : const [Color(0xFF10350C), Color(0xFF092507)],
          ),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.11),
                    blurRadius: 28,
                    offset: const Offset(0, 10),
                  ),
                ]
              : colors.isLight
              ? LandingLight.shadow
              : const [],
        ),
        child: Stack(
          children: [
            Positioned(
              left: -36,
              bottom: -48,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.primary.withValues(alpha: 0.025),
                ),
              ),
            ),

            Positioned(
              right: -18,
              bottom: -24,
              child: Icon(
                Icons.eco_rounded,
                size: 145,
                color: colors.primary.withValues(alpha: 0.045),
              ),
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: colors.isLight ? LandingLight.iconFill : colors.selection,
                        borderRadius: BorderRadius.circular(AppRadius.medium),
                        border: Border.all(
                          color: colors.primary.withValues(alpha: 0.28),
                        ),
                      ),
                      child: Icon(widget.icon, color: colors.primary, size: 26),
                    ),

                    const Spacer(),

                    Text(
                      widget.number,
                      style: TextStyle(
                        color: colors.primary.withValues(alpha: 0.76),
                        fontSize: 31,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Text(
                  widget.title,
                  style: TextStyle(
                    color: colors.heading,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  widget.description,
                  style: TextStyle(
                    color: colors.description,
                    fontSize: 15,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HorizontalConnector extends StatelessWidget {
  const _HorizontalConnector();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: 46,
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1.5,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colors.primary.withValues(alpha: 0.18),
                    colors.primary.withValues(alpha: 0.85),
                  ],
                ),
              ),
            ),
          ),

          Container(
            width: 31,
            height: 31,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.isLight ? colors.surface : const Color(0xFF061806),
              border: Border.all(
                color: colors.primary.withValues(alpha: 0.75),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.primary.withValues(alpha: 0.12),
                  blurRadius: 12,
                ),
              ],
            ),
            child: Icon(
              Icons.chevron_right_rounded,
              color: colors.primary,
              size: 21,
            ),
          ),

          Expanded(
            child: Container(
              height: 1.5,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colors.primary.withValues(alpha: 0.85),
                    colors.primary.withValues(alpha: 0.18),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VerticalConnector extends StatelessWidget {
  const _VerticalConnector();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        Container(
          width: 1.4,
          height: 20,
          color: colors.primary.withValues(alpha: 0.55),
        ),

        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.isLight ? colors.surface : const Color(0xFF061806),
            border: Border.all(
              color: colors.primary.withValues(alpha: 0.75),
              width: 1.2,
            ),
          ),
          child: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: colors.primary,
            size: 21,
          ),
        ),

        Container(
          width: 1.4,
          height: 20,
          color: colors.primary.withValues(alpha: 0.55),
        ),
      ],
    );
  }
}

class _WorkflowStrip extends StatelessWidget {
  const _WorkflowStrip({required this.isMobile});

  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(maxWidth: 940),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 30,
        vertical: isMobile ? 20 : 22,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.extraLarge),
        border: Border.all(color: colors.primary.withValues(alpha: 0.68)),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: colors.isLight
              ? colors.mintStrip
              : const [Color(0xFF0A2408), Color(0xFF153F10), Color(0xFF0A2208)],
        ),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.06),
            blurRadius: 20,
          ),
        ],
      ),
      child: isMobile
          ? Column(
              children: [
                Icon(Icons.science_outlined, color: colors.primary, size: 34),
                SizedBox(height: 12),
                Text(
                  'A simple, research-oriented workflow for guso quality assessment.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.heading,
                    fontSize: 15,
                    height: 1.45,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.science_outlined, color: colors.primary, size: 35),

                SizedBox(width: 22),

                SizedBox(
                  height: 40,
                  child: VerticalDivider(color: colors.panelBorder),
                ),

                SizedBox(width: 22),

                Flexible(
                  child: Text(
                    'A simple, research-oriented workflow for guso quality assessment.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.heading,
                      fontSize: 15,
                      height: 1.45,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _HowItWorksBackground extends StatelessWidget {
  const _HowItWorksBackground();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Stack(
      children: [
        Positioned(
          top: -220,
          left: -120,
          child: Container(
            width: 560,
            height: 420,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: colors.primary.withValues(alpha: 0.07),
                width: 1.2,
              ),
            ),
          ),
        ),

        Positioned(
          top: -150,
          left: -40,
          child: Transform.rotate(
            angle: -0.20,
            child: Container(
              width: 660,
              height: 280,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: colors.primary.withValues(alpha: 0.045),
                ),
              ),
            ),
          ),
        ),

        Positioned(
          right: -240,
          top: 130,
          child: Container(
            width: 520,
            height: 520,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.primary.withValues(alpha: 0.032),
            ),
          ),
        ),

        Positioned(
          left: -70,
          bottom: -70,
          child: Transform.rotate(
            angle: -0.55,
            child: Icon(
              Icons.eco_rounded,
              size: 250,
              color: colors.primary.withValues(alpha: 0.055),
            ),
          ),
        ),

        Positioned(
          right: -50,
          bottom: -90,
          child: Transform.rotate(
            angle: 0.55,
            child: Icon(
              Icons.eco_rounded,
              size: 280,
              color: colors.primary.withValues(alpha: 0.050),
            ),
          ),
        ),
      ],
    );
  }
}
