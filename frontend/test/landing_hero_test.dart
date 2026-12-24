import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/widgets/landing/landing_hero.dart';

void main() {
  for (final width in [320.0, 768.0, 1440.0]) {
    testWidgets('hero preview and guide action at $width', (tester) async {
      await tester.binding.setSurfaceSize(Size(width, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      var guideOpened = false;
      var started = false;
      Future<void> show() async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: LandingHero(
                  desktopBreakpoint: 1200,
                  mobileBreakpoint: 768,
                  maxContentWidth: 1440,
                  onGetStartedPressed: () => started = true,
                  onExploreGuidePressed: () => guideOpened = true,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await show();
      for (final asset in ['web-result', 'mobile-upload']) {
        expect(
          find.image(AssetImage('assets/images/landing/$asset.png')),
          findsOneWidget,
        );
      }
      await tester.ensureVisible(find.text('Explore seaweed guide'));
      await tester.tap(find.text('Explore seaweed guide'));
      expect(guideOpened, isTrue);
      await tester.tap(find.text('Get started'));
      expect(started, isTrue);
    });
  }
}
