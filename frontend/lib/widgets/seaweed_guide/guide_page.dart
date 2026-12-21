import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../providers/seaweed_language_provider.dart';
import '../landing/landing_background.dart';
import '../layout/page_content.dart';

typedef GuideNavigation = ({Widget navbar, Widget footer});

class GuideBackButton extends StatelessWidget {
  const GuideBackButton({super.key, required this.toLanding});
  final bool toLanding;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => Navigator.of(context).pop(),
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.surfaceDark,
        foregroundColor: AppColors.primary,
        side: BorderSide(color: AppColors.primary.withValues(alpha: 0.55)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
      icon: const Icon(Icons.arrow_back_rounded, size: 19),
      label: Text(toLanding ? 'Back to Landing Page' : 'Back to Seaweed Guide'),
    );
  }
}

class GuideHeader extends StatelessWidget {
  const GuideHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.menu_book_outlined, color: AppColors.primary, size: 32),
            SizedBox(width: 14),
            Expanded(
              child: Text(
                'Seaweed Guide',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        Text(
          'Explore seaweeds by name, appearance, habitat, and common uses.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 17,
            height: 1.5,
          ),
        ),
        SizedBox(height: 28),
      ],
    );
  }
}

class GuidePage extends StatelessWidget {
  const GuidePage({super.key, required this.child, this.navigation});
  final Widget child;
  final GuideNavigation? navigation;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (navigation != null) navigation!.navbar,
        Expanded(
          child: LayoutBuilder(
            builder: (context, bounds) {
              return LandingBackground(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PageContent(minHeight: bounds.maxHeight, child: child),
                      if (navigation != null) navigation!.footer,
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class GuideLanguageSelector extends StatelessWidget {
  final SeaweedLanguage selectedLanguage;

  const GuideLanguageSelector({super.key, required this.selectedLanguage});

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SegmentedButton<SeaweedLanguage>(
        segments: SeaweedLanguage.values.map((language) {
          return ButtonSegment<SeaweedLanguage>(
            value: language,
            label: Text(language.label),
          );
        }).toList(),
        selected: {selectedLanguage},
        showSelectedIcon: false,
        onSelectionChanged: (selection) {
          if (selection.isEmpty) {
            return;
          }

          context.read<SeaweedLanguageProvider>().setLanguage(selection.first);
        },
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.primaryDark;
            }

            return AppColors.surface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.primary;
            }

            return AppColors.textSecondary;
          }),
          side: WidgetStateProperty.all(
            const BorderSide(color: AppColors.disabled),
          ),
        ),
      ),
    );
  }
}
