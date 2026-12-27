import 'package:frontend/widgets/seaweed_guide/guide_photo.dart';
import 'package:frontend/app/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/providers/seaweed_language_provider.dart';
import 'package:frontend/screens/landing/landing_screen.dart';
import 'package:frontend/screens/seaweed_guide/seaweed_guide_screen.dart';
import 'package:frontend/screens/seaweed_guide/seaweed_detail_screen.dart';
import 'package:frontend/widgets/landing/landing_footer.dart';
import 'package:frontend/widgets/landing/landing_navbar.dart';
import 'package:frontend/widgets/seaweed_guide/seaweed_card.dart';
import 'package:provider/provider.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    double width,
    Widget home, {
    ThemeData? theme,
  }) async {
    await tester.binding.setSurfaceSize(Size(width, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => SeaweedLanguageProvider(),
        child: MaterialApp(
          theme: theme ?? AppTheme.darkTheme,
          home: Scaffold(body: home),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, Finder target) async {
    await Scrollable.ensureVisible(tester.element(target), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  for (final theme in [AppTheme.darkTheme, AppTheme.lightTheme]) {
    testWidgets('${theme.brightness} missing guide photo', (tester) async {
      await show(
        tester,
        320,
        const GuidePhoto('assets/missing.jpg'),
        theme: theme,
      );
      expect(find.text('Photo unavailable'), findsOneWidget);
    });
    for (final width in [320.0, 768.0, 1440.0]) {
      testWidgets(
        '${theme.brightness} guide search, language and detail at $width',
        (tester) async {
          await show(tester, width, const SeaweedGuideScreen(), theme: theme);
          expect(find.byType(LandingFooterBottom), findsNothing);
          expect(find.text('Get started'), findsNothing);
          await tester.enterText(find.byType(TextField), 'no-such-seaweed');
          await tester.pumpAndSettle();
          expect(find.byType(SeaweedCard), findsNothing);
          await press(tester, find.text('Clear Search'));
          expect(find.byType(SeaweedCard), findsWidgets);
          await tester.enterText(find.byType(TextField), 'guso');
          await tester.pumpAndSettle();
          expect(find.byType(SeaweedCard), findsOneWidget);
          await press(tester, find.text('Bisaya'));
          expect(find.text('Guso'), findsOneWidget);
          await press(tester, find.text('View details'));
          expect(find.byType(SeaweedDetailScreen), findsOneWidget);
          expect(find.byType(LandingFooterBottom), findsNothing);
          await press(tester, find.text('Back to Seaweed Guide'));
          expect(find.byType(SeaweedCard), findsOneWidget);
          await press(tester, find.byTooltip('Clear search'));
          expect(find.byType(SeaweedCard), findsWidgets);
        },
      );
    }
  }
  for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
    testWidgets('${theme.brightness} public guide footers return to landing', (
      tester,
    ) async {
      await show(tester, 1440, const LandingScreen(), theme: theme);
      await press(tester, find.text('View guso details'));
      expect(find.text('Back to Landing Page'), findsOneWidget);
      await press(
        tester,
        find.descendant(
          of: find.byType(LandingFooter),
          matching: find.text('Home'),
        ),
      );
      await press(tester, find.text('Explore seaweed guide').first);
      await press(tester, find.text('View details').first);
      await press(tester, find.text('Get started'));
      expect(find.byKey(const ValueKey('landing-register')), findsOneWidget);
    });
    testWidgets(
      '${theme.brightness} public guide and details share landing navigation',
      (tester) async {
        await show(tester, 1440, const LandingScreen(), theme: theme);
        final bar = find.byType(LandingNavbar);
        await press(tester, find.text('Explore seaweed guide').first);
        expect(
          tester.widget<LandingNavbar>(bar).activeSection,
          LandingSection.seaweedGuide,
        );
        expect(
          tester.getBottomLeft(bar).dy,
          lessThan(tester.getTopLeft(find.text('Back to Landing Page')).dy),
        );
        await tester.enterText(find.byType(TextField), 'guso');
        await tester.pumpAndSettle();
        await press(tester, find.text('View details'));
        await press(tester, find.text('Back to Seaweed Guide'));
        expect(find.byType(SeaweedCard), findsOneWidget);
        await press(tester, find.text('View details'));
        await tester.tap(
          find.descendant(of: bar, matching: find.text('About')),
        );
        await tester.pumpAndSettle();
        expect(
          tester.widget<LandingNavbar>(bar).activeSection,
          LandingSection.about,
        );
        await press(tester, find.text('View guso details'));
        await tester.tap(
          find.descendant(of: bar, matching: find.text('Log in')),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('landing-login')), findsOneWidget);
      },
    );
  }
}
