import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/app/app.dart';
import 'package:mobile/screens/auth/login_screen.dart';

void main() {
  for (final light in [false, true]) {
    group(light ? 'Light' : 'Dark', () => _runFlow(light));
  }
}

void _runFlow(bool light) {
  for (final resume in [false, true]) {
    testWidgets(
      'Email verification from ${resume ? "login" : "registration"}',
      (tester) async {
        tester.view.physicalSize = const Size(360, 740);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        const email = 'sample@example.org';
        const password = 'Sample123!';
        var sends = 0;
        final requests = <Map<String, dynamic>>[];
        await http.runWithClient(
          () async {
            await tester.pumpWidget(GusoMobileApp(lightMode: light));
            expect(
              Theme.of(tester.element(find.text('Log in'))).brightness,
              light ? Brightness.light : Brightness.dark,
            );
            Future<void> tap(String text) async {
              final target = find.text(text);
              await tester.ensureVisible(target);
              await tester.pumpAndSettle();
              await tester.tap(target);
              await tester.pumpAndSettle();
            }

            await tap(resume ? 'Log in' : 'Create account');
            final values = resume
                ? [email, password]
                : ['Test', 'User', email, '09123456789', password, password];
            for (var i = 0; i < values.length; i++) {
              await tester.enterText(
                find.byType(TextFormField).at(i),
                values[i],
              );
            }
            await tap(resume ? 'Log in' : 'Create account');
            await tap(resume ? 'Send verification code' : 'Send code');
            expect(sends, 1);
            expect(find.byType(TextField), findsOneWidget);
            expect(find.textContaining('s***@example.org'), findsOneWidget);
            await tester.enterText(find.byType(TextField), '123');
            await tap('Verify account');
            expect(
              find.text('Enter the six-digit verification code.'),
              findsOneWidget,
            );
            await tester.pump(const Duration(seconds: 61));
            await tap('Resend code');
            expect(sends, 2);
            await tester.enterText(find.byType(TextField), '123456');
            await tap('Verify account');
            expect(find.byType(LoginScreen), findsOneWidget);
            expect(
              find.text('Email verified. You can now log in.'),
              findsOneWidget,
            );
            expect(requests.last['code'], '123456');
            for (final body in requests) {
              expect(body['password'], password);
              expect(body['email'], email);
            }
          },
          () => MockClient((req) async {
            switch (req.url.path) {
              case '/auth/login':
                return http.Response('{"detail":"Unverified account"}', 403);
              case '/auth/register':
                return http.Response(
                  jsonEncode({
                    'user': {'email': email},
                  }),
                  201,
                );
              case '/auth/otp/email/send':
                requests.add(jsonDecode(req.body));
                sends++;
                return http.Response('{}', 200);
              case '/auth/otp/email/verify':
                requests.add(jsonDecode(req.body));
                return http.Response(
                  '{"email_verified":true,"is_verified":true}',
                  200,
                );
              default:
                throw StateError('Unexpected path');
            }
          }),
        );
      },
    );
  }
}
