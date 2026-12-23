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
    final colors = Theme.of(context).colorScheme;
    return OutlinedButton.icon(
      onPressed: () => Navigator.of(context).pop(),
      style: OutlinedButton.styleFrom(
        backgroundColor: colors.inset,
        foregroundColor: colors.primary,
        side: BorderSide(color: colors.primary.withValues(alpha: 0.55)),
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
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.menu_book_outlined, color: colors.primary, size: 32),
            SizedBox(width: 14),
            Expanded(
              child: Text(
                'Seaweed Guide',
                style: TextStyle(
                  color: colors.heading,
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
            color: colors.description,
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
              return LandingBackground.workspace(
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
    final colors = Theme.of(context).colorScheme;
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
              return colors.selection;
            }

            return colors.surface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return colors.primary;
            }

            return colors.description;
          }),
          side: WidgetStateProperty.all(BorderSide(color: colors.panelBorder)),
        ),
      ),
    );
  }
}
