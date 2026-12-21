import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app/app.dart';
import 'package:flutter/material.dart';

void main() {
  for (final (path, title) in [
    ('/login', 'Welcome back'),
    ('/register', 'Create your gUSo account'),
    ('/forgot-password', 'Send recovery code'),
  ]) {
    testWidgets('refresh on $path restores the signed-out form', (tester) async {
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
