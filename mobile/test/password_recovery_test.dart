import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/app/app.dart';
import 'package:mobile/screens/auth/login_screen.dart';
import 'package:mobile/screens/auth/register_screen.dart';

void main() {
  for (final light in [false, true]) {
    group(light ? 'Light' : 'Dark', () => _runFlow(light));
  }
}

void _runFlow(bool light) {
  for (final identifier in ['sample@example.org', '09123456789']) {
    testWidgets('Recover password using $identifier', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      final fields = find.byType(TextFormField);
      final requests = <Map<String, dynamic>>[];
      Future<void> tap(String text) async {
        final target = find.text(text);
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await http.runWithClient(
        () async {
          await tester.pumpWidget(GusoMobileApp(lightMode: light));
          expect(
            Theme.of(tester.element(find.text('Log in'))).brightness,
            light ? Brightness.light : Brightness.dark,
          );
          await tap('Log in');
          await tap('Forgot password?');
          await tap('Create account');
          expect(find.byType(RegisterScreen), findsOneWidget);
          await tap('Log in');
          await tap('Forgot password?');
          await tap('Send recovery code');
          expect(requests, isEmpty);
          await tester.enterText(fields.first, identifier);
          await tap('Send recovery code');
          expect(requests.single['identifier'], identifier);
          await tester.pump(const Duration(seconds: 61));
          await tap('Resend code');
          expect(requests.length, 2);
          tester.view.viewInsets = const FakeViewPadding(bottom: 220);
          await tester.enterText(fields.first, '123');
          await tester.enterText(fields.at(1), 'Example123!');
          await tester.enterText(fields.last, 'mismatch');
          await tap('Reset password');
          expect(find.text('Passwords do not match.'), findsOneWidget);
          expect(find.text('Enter a valid six-digit code.'), findsOneWidget);
          expect(requests.length, 2);
          await tester.enterText(fields.first, '123456');
          await tester.enterText(fields.last, 'Example123!');
          await tap('Reset password');
          expect(requests.last, {
            'identifier': identifier,
            'code': '123456',
            'new_password': 'Example123!',
            'confirm_password': 'Example123!',
          });
          expect(find.text('Password reset'), findsOneWidget);
          await tap('Back to login');
          expect(find.byType(LoginScreen), findsOneWidget);
        },
        () => MockClient((req) async {
          requests.add(jsonDecode(req.body));
          return switch (req.url.path) {
            '/auth/password-reset/request' => http.Response('{}', 202),
            '/auth/password-reset/confirm' => http.Response('{}', 200),
            _ => throw StateError('Unexpected path'),
          };
        }),
      );
    });
  }
}
