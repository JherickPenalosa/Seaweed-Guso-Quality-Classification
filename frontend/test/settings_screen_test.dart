import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/providers/settings_provider.dart';
import 'package:frontend/screens/settings/settings_screen.dart';
import 'package:provider/provider.dart';

void main() {
  for (final width in [320.0, 1280.0]) {
    testWidgets('Settings and account safeguards at $width', (tester) async {
      await tester.binding.setSurfaceSize(Size(width, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final settings = SettingsProvider();
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: settings,
          child: const MaterialApp(home: Scaffold(body: SettingsScreen())),
        ),
      );
      Future<void> tap(String label) async {
        final target = find.text(label);
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tap('Show confidence');
      expect(settings.showConfidence, isFalse);
      await tap('Show image quality');
      expect(settings.showImageQuality, isFalse);
      await tap('Confirm before discarding results');
      expect(settings.confirmBeforeDiscard, isFalse);

      expect(find.text('Log out'), findsNothing);
      await tap('Delete account');
      final fields = find.byType(TextField);
      expect(fields, findsNWidgets(2));
      expect(tester.widget<TextField>(fields.first).obscureText, isTrue);
      bool enabled() =>
          tester.widget<FilledButton>(find.byType(FilledButton)).onPressed !=
          null;
      expect(enabled(), isFalse);
      await tester.enterText(fields.last, 'DELETE');
      await tester.pump();
      expect(enabled(), isFalse);
      await tester.enterText(fields.first, 'example');
      await tester.pump();
      expect(enabled(), isTrue);
      await tester.enterText(fields.last, 'delete');
      await tester.pump();
      expect(enabled(), isFalse);
      await tap('Cancel');
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Settings'), findsOneWidget);
    });
  }
}
