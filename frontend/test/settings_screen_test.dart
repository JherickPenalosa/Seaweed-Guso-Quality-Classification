import 'package:frontend/services/auth_service.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:flutter/material.dart';
import 'package:frontend/app/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/providers/settings_provider.dart';
import 'package:frontend/screens/settings/settings_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:frontend/providers/classification_provider.dart';

void main() {
  setUpAll(() {
    final previous = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({
          'guso_access_token': 'test-session',
        });
    addTearDown(() async {
      await AuthService.clearSession();
      SharedPreferencesAsyncPlatform.instance = previous;
    });
  });
  for (final width in [320.0, 1280.0]) {
    testWidgets('Settings and account safeguards at $width', (tester) async {
      await tester.binding.setSurfaceSize(Size(width, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues({});
      await AuthService.restoreSession();
      final settings = SettingsProvider();
      final classification = ClassificationProvider()..setUnsavedResult(true);
      addTearDown(classification.dispose);
      addTearDown(settings.dispose);
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: settings,
          child: ChangeNotifierProvider.value(
            value: classification,
            child: const ThemedApp(home: Scaffold(body: SettingsScreen())),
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

      Brightness appearance() =>
          Theme.of(tester.element(find.text('Appearance'))).brightness;
      expect(appearance(), Brightness.dark);
      await tap('Light');
      expect(appearance(), Brightness.light);
      final restored = SettingsProvider();
      await restored.restoreAppearance();
      expect(restored.themeMode, ThemeMode.light);
      restored.dispose();
      final platform = tester.binding.platformDispatcher;
      addTearDown(platform.clearPlatformBrightnessTestValue);
      platform.platformBrightnessTestValue = Brightness.dark;
      await tap('System');
      expect(appearance(), Brightness.dark);
      platform.platformBrightnessTestValue = Brightness.light;
      await tester.pumpAndSettle();
      expect(appearance(), Brightness.light);
      await tap('Dark');
      expect(appearance(), Brightness.dark);
      expect(classification.hasUnsavedResult, isTrue);
      if (width == 320) await tap('Light');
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
      var requests = 0;
      await http.runWithClient(
        () async {
          await tap('Delete account');
          await tester.enterText(fields.first, 'example');
          await tester.enterText(fields.last, 'DELETE');
          await tester.pump();
          await tester.tap(find.byType(FilledButton));
          await tester.pumpAndSettle();
        },
        () => MockClient((request) async {
          requests++;
          return http.Response('{"deleted":false}', 200);
        }),
      );
      expect(requests, 1);
      expect(AuthService.hasAccessToken, isTrue);
      expect(
        find.textContaining('We could not confirm deletion'),
        findsOneWidget,
      );
      expect(classification.hasUnsavedResult, isTrue);
    });
  }
}
