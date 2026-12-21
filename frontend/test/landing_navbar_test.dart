import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/screens/landing/landing_screen.dart';
import 'package:frontend/widgets/landing/landing_navbar.dart';

void main() {
  testWidgets('section follows navigation and manual scrolling', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    // The test font uses full-em glyphs in the fixed-height landing cards.
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(1440, 900),
            textScaler: TextScaler.linear(0.8),
          ),
          child: LandingScreen(),
        ),
      ),
    );
    final nav = find.byType(LandingNavbar);
    LandingSection? active() => tester.widget<LandingNavbar>(nav).activeSection;
    expect(active(), LandingSection.home);
    for (final section in LandingSection.values.skip(1)) {
      await tester.tap(
        find.descendant(of: nav, matching: find.text(section.label)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(active(), section);
    }
    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(0);
    await tester.pump();
    expect(active(), LandingSection.home);
  });

  testWidgets('compact menu and login retain their actions', (tester) async {
    String? action;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 320,
            height: 76,
            child: LandingNavbar(
              onHomePressed: () => action = 'home',
              onAboutPressed: () => action = 'about',
              onHowItWorksPressed: () => action = 'steps',
              onSeaweedGuidePressed: () => action = 'guide',
              onLoginPressed: () => action = 'login',
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Seaweed Guide'));
    await tester.pumpAndSettle();
    expect(action, 'guide');
    await tester.tap(find.text('Log in'));
    expect(action, 'login');
  });
}
