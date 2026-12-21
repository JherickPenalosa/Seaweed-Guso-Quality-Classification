import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../common/guso_logo.dart';

enum LandingSection {
  home('Home', Icons.home_outlined),
  about('About', Icons.info_outline_rounded),
  howItWorks('How It Works', Icons.account_tree_outlined),
  seaweedGuide('Seaweed Guide', Icons.menu_book_outlined);

  const LandingSection(this.label, this.icon);
  final String label;
  final IconData icon;
}

class LandingNavbar extends StatelessWidget {
  const LandingNavbar({
    super.key,
    required this.onHomePressed,
    required this.onAboutPressed,
    required this.onHowItWorksPressed,
    required this.onSeaweedGuidePressed,
    required this.onLoginPressed,
    this.activeSection = LandingSection.home,
    this.desktopBreakpoint = 1200,
    this.mobileBreakpoint = 768,
    this.maxContentWidth = 1440,
  });

  final VoidCallback onHomePressed;
  final VoidCallback onAboutPressed;
  final VoidCallback onHowItWorksPressed;
  final VoidCallback onSeaweedGuidePressed;
  final VoidCallback onLoginPressed;

  final double desktopBreakpoint;
  final double mobileBreakpoint;
  final double maxContentWidth;

  final LandingSection? activeSection;

  void _select(LandingSection section) {
    final action = switch (section) {
      LandingSection.home => onHomePressed,
      LandingSection.about => onAboutPressed,
      LandingSection.howItWorks => onHowItWorksPressed,
      LandingSection.seaweedGuide => onSeaweedGuidePressed,
    };
    action();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxContentWidth),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
            final compact = width < mobileBreakpoint || width < 840 * scale;
            final padding = width >= desktopBreakpoint
                ? 64.0
                : width < mobileBreakpoint
                ? 20.0
                : 36.0;
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: padding),
              child: Row(
                children: [
                  const SizedBox(
                    width: 84,
                    child: FittedBox(fit: BoxFit.scaleDown, child: GusoLogo()),
                  ),
                  const Spacer(),
                  if (!compact) ...[
                    for (final section in LandingSection.values)
                      _NavbarLink(
                        label: section.label,
                        selected: activeSection == section,
                        onPressed: () => _select(section),
                      ),
                    const SizedBox(width: 24),
                  ],
                  FilledButton(
                    onPressed: onLoginPressed,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.background,
                      overlayColor: Colors.black,
                      minimumSize: Size(compact ? 80 : 104, 40),
                      padding: EdgeInsets.symmetric(
                        horizontal: compact ? 12 : 22,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: const Text('Log in'),
                  ),
                  if (compact) ...[
                    const SizedBox(width: 8),
                    PopupMenuButton<LandingSection>(
                      tooltip: 'Open navigation menu',
                      color: AppColors.surface,
                      position: PopupMenuPosition.under,
                      icon: const Icon(
                        Icons.menu_rounded,
                        color: AppColors.textPrimary,
                      ),
                      onSelected: _select,
                      itemBuilder: (_) => [
                        for (final section in LandingSection.values)
                          PopupMenuItem(
                            value: section,
                            child: Semantics(
                              selected: activeSection == section,
                              child: Row(
                                children: [
                                  Icon(
                                    section.icon,
                                    size: 20,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      section.label,
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  if (activeSection == section)
                                    const Icon(
                                      Icons.check,
                                      color: AppColors.primary,
                                      size: 18,
                                    ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NavbarLink extends StatelessWidget {
  const _NavbarLink({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: selected
              ? AppColors.primary
              : AppColors.textSecondary,
          overlayColor: AppColors.primary,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Text(label),
            ),
            Positioned(
              bottom: 1,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                width: selected ? 24 : 0,
                height: 3,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
