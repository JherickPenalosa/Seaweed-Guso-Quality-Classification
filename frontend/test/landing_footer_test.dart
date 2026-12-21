import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/widgets/landing/landing_footer.dart';

void main() {
  for (final width in [320.0, 768.0, 1200.0, 1440.0]) {
    testWidgets('footer actions at $width', (tester) async {
      await tester.binding.setSurfaceSize(Size(width, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final taps = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: LandingFooter(
                desktopBreakpoint: 1200,
                mobileBreakpoint: 768,
                maxContentWidth: 1440,
                onHomePressed: () => taps.add('Home'),
                onAboutPressed: () => taps.add('About'),
                onHowItWorksPressed: () => taps.add('How It Works'),
                onSeaweedGuidePressed: () => taps.add('Seaweed Guide'),
                onGetStartedPressed: () => taps.add('Get started'),
              ),
            ),
          ),
        ),
      );
      const labels = [
        'Home',
        'About',
        'How It Works',
        'Seaweed Guide',
        'Get started',
      ];
      for (final label in labels) {
        await tester.ensureVisible(find.text(label));
        await tester.tap(find.text(label));
      }
      expect(taps, labels);
    });
  }
}
