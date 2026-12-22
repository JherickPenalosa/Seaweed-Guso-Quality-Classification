import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app/theme.dart';
import 'package:mobile/providers/auth_provider.dart';
import 'package:mobile/providers/settings_provider.dart';
import 'package:mobile/screens/settings/settings_screen.dart';
import 'package:provider/provider.dart';

class TestAuth extends AuthProvider {
  int logouts = 0;
  @override
  void logout() {
    logouts++;
  }
}

void main() {
  testWidgets(
    'Settings switches update the existing preferences and logout requires confirmation',
    (tester) async {
      final settings = SettingsProvider();
      final auth = TestAuth();
      await tester.pumpWidget(screen(settings, auth));
      for (final title in [
        'Show confidence',
        'Show image quality',
        'Confirm before discarding results',
      ]) {
        await tester.ensureVisible(find.text(title));
        await tester.tap(find.text(title));
        await tester.pumpAndSettle();
      }
      expect(settings.showConfidence, isFalse);
      expect(settings.showImageQuality, isFalse);
      expect(settings.confirmBeforeDiscard, isFalse);
      await tester.ensureVisible(find.text('Log out'));
      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(auth.logouts, 0);
      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Log out'));
      await tester.pumpAndSettle();
      expect(auth.logouts, 1);
    },
  );
  testWidgets(
    'Delete dialog validates blank password and can be cancelled on small phones',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      final auth = TestAuth();
      await tester.pumpWidget(screen(SettingsProvider(), auth));
      await tester.ensureVisible(find.text('Delete account'));
      await tester.tap(find.text('Delete account'));
      await tester.pumpAndSettle();
      expect(find.text('Delete account?'), findsOneWidget);
      await tester.showKeyboard(find.byType(TextField));
      tester.view.viewInsets = const FakeViewPadding(bottom: 230);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Delete account'));
      await tester.pumpAndSettle();
      expect(find.text('Enter your current password.'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(auth.logouts, 0);
    },
  );
}

Widget screen(SettingsProvider settings, TestAuth auth) => MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => settings),
    ChangeNotifierProvider<AuthProvider>(create: (_) => auth),
  ],
  child: MaterialApp(theme: AppTheme.darkTheme, home: const SettingsScreen()),
);
