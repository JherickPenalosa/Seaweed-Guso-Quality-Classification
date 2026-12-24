import 'dart:io';

import 'package:provider/provider.dart';
import 'package:mobile/providers/settings_provider.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app/theme.dart';
import 'package:mobile/data/seaweed_data.dart';
import 'package:mobile/screens/seaweed_guide/seaweed_guide_screen.dart';

void main() {
  test('All seven guide entries have photos and translated details', () {
    expect(SeaweedData.seaweeds.length, 7);
    for (final entry in SeaweedData.seaweeds) {
      expect(File(entry.imagePath).existsSync(), isTrue, reason: entry.id);
      for (final language in ['English', 'Filipino', 'Bisaya']) {
        for (final value in [
          entry.getName(language),
          entry.getDescription(language),
          entry.getIdentification(language),
          entry.getHabitat(language),
          entry.getUses(language),
        ]) {
          expect(value.trim(), isNotEmpty);
        }
      }
    }
  });
  for (final light in [false, true]) {
    testWidgets(
      'light=$light Guide filters and keeps search after switching detail language',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => SettingsProvider(lightMode: light),
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const SeaweedGuideScreen(),
            ),
          ),
        );
        Future<void> tap(String label) async {
          final target = find.text(label);
          await tester.ensureVisible(target);
          await tester.pumpAndSettle();
          await tester.tap(target);
          await tester.pumpAndSettle();
        }

        final brightness = light ? Brightness.light : Brightness.dark;
        expect(
          Theme.of(tester.element(find.byType(TextField))).brightness,
          brightness,
        );
        expect(find.text('7 entries'), findsOneWidget);
        await tester.enterText(find.byType(TextField), 'xyz');
        await tester.pumpAndSettle();
        expect(find.text('No matches'), findsOneWidget);
        await tap('Clear search');
        await tap('Filipino');
        await tester.drag(find.byType(ListView), const Offset(0, 700));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'guso');
        await tester.pumpAndSettle();
        expect(find.text('1 entry'), findsOneWidget);
        await tap('View details');
        final entry = SeaweedData.findById('kappaphycus')!;
        expect(find.text(entry.filipinoDescription), findsOneWidget);
        expect(
          Theme.of(tester.element(find.text(entry.filipinoDescription)))
              .brightness,
          brightness,
        );
        await tap('Bisaya');
        expect(find.text(entry.bisayaDescription), findsOneWidget);
        await tester.scrollUntilVisible(find.text('Common uses'), 180);
        expect(find.text(entry.bisayaUses), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('Guso'), findsOneWidget);
        await tester.drag(find.byType(ListView), const Offset(0, 900));
        await tester.pumpAndSettle();
        expect(
          tester.widget<TextField>(find.byType(TextField)).controller!.text,
          'guso',
        );
        await tester.enterText(find.byType(TextField), 'Caulerpa lentillifera');
        await tester.pumpAndSettle();
        expect(find.text('Lato'), findsOneWidget);
      },
    );
  }
}
