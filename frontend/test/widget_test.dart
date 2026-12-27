import 'package:flutter/services.dart';
import 'package:frontend/providers/settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app/app.dart';
import 'package:flutter/material.dart';

void main() {
  for (final mode in [ThemeMode.dark, ThemeMode.light]) {
    testWidgets('Landing and registration resize in $mode', (tester) async {
      final prefs = SettingsProvider();
      await prefs.setThemeMode(mode);
      prefs.dispose();
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const GusoApp());
      await tester.pumpAndSettle();
      for (final size in const [
        Size(1200, 650),
        Size(768, 580),
        Size(320, 568),
      ]) {
        await tester.binding.setSurfaceSize(size);
        await tester.pumpAndSettle();
        expect(find.text('Get started'), findsWidgets);
      }
      final start = find.text('Get started').first;
      await Scrollable.ensureVisible(tester.element(start), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(start);
      await tester.pumpAndSettle();
      expect(find.text('Create your gUSo account'), findsOneWidget);
      final field = find.byType(TextField).first;
      await tester.enterText(field, 'Alex');
      await tester.binding.setSurfaceSize(const Size(1440, 800));
      await tester.pumpAndSettle();
      expect(find.text('Alex'), findsOneWidget);
      expect(
        Theme.of(tester.element(field)).brightness,
        mode == ThemeMode.light ? Brightness.light : Brightness.dark,
      );
    });
  }
  for (final path in [
    '/about',
    '/how-it-works',
    '/seaweed-guide-preview',
    '/seaweed-guide/sea-grapes',
    '/history',
  ]) {
    testWidgets('signed-out refresh on $path reports the visible URL', (
      tester,
    ) async {
      String? url;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.navigation,
        (call) async {
          if (call.method == 'routeInformationUpdated') {
            url = call.arguments['uri'];
          }
          return null;
        },
      );
      final platform = tester.binding.platformDispatcher;
      platform.defaultRouteNameTestValue = path;
      addTearDown(platform.clearDefaultRouteNameTestValue);
      await tester.pumpWidget(const GusoApp());
      await tester.pumpAndSettle();
      expect(url, path == '/history' ? '/' : path);
    });
  }
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets(
    'Restored appearance reaches login and changing it keeps the form and route',
    (tester) async {
      final prefs = SettingsProvider();
      await prefs.setThemeMode(ThemeMode.light);
      prefs.dispose();
      final platform = tester.binding.platformDispatcher;
      platform.defaultRouteNameTestValue = '/login';
      addTearDown(platform.clearDefaultRouteNameTestValue);
      await tester.pumpWidget(const GusoApp());
      await tester.pumpAndSettle();
      final field = find.byType(TextField).first;
      expect(Theme.of(tester.element(field)).brightness, Brightness.light);
      await tester.enterText(field, 'sample@example.com');
      await tester
          .element(field)
          .read<SettingsProvider>()
          .setThemeMode(ThemeMode.dark);
      await tester.pumpAndSettle();
      expect(Theme.of(tester.element(field)).brightness, Brightness.dark);
      expect(find.text('sample@example.com'), findsOneWidget);
      expect(find.text('Welcome back'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Get started'), findsWidgets);
    },
  );

  for (final (path, title) in [
    ('/login', 'Welcome back'),
    ('/register', 'Create your gUSo account'),
    ('/forgot-password', 'Send recovery code'),
  ]) {
    testWidgets('refresh on $path restores the signed-out form', (
      tester,
    ) async {
      final dispatcher = tester.binding.platformDispatcher;
      dispatcher.defaultRouteNameTestValue = path;
      addTearDown(dispatcher.clearDefaultRouteNameTestValue);
      await tester.pumpWidget(const GusoApp());
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      if (path == '/forgot-password') {
        expect(find.text('Welcome back'), findsOneWidget);
      } else {
        expect(find.byType(TextField), findsNothing);
        expect(find.text('Get started'), findsWidgets);
      }
    });
  }

  testWidgets('gUSo app builds without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const GusoApp());

    expect(find.byType(GusoApp), findsOneWidget);
  });
}
