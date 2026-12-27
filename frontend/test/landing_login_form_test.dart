import 'dart:async';

import 'package:frontend/screens/landing/forgot_password_screen.dart';
import 'package:frontend/app/theme.dart';
import 'package:flutter/material.dart';
import 'package:frontend/screens/home/home_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/screens/landing/auth_screen.dart';
import 'package:frontend/screens/landing/landing_screen.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/widgets/landing/landing_navbar.dart';
import 'package:frontend/widgets/landing/landing_device_preview.dart';

class _RejectedLogin extends AuthService {
  String? identifierReceived, passwordReceived;
  @override
  Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) async {
    identifierReceived = identifier;
    passwordReceived = password;
    throw Exception('Invalid email/contact number or password.');
  }
}

class _AcceptedLogin extends AuthService {
  @override
  Future<Map<String, dynamic>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String contactNumber,
    required String password,
    required String confirmPassword,
  }) async => {};

  @override
  Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) async => {};
}

class _Destination extends NavigatorObserver {
  MaterialPageRoute<void>? last;
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is MaterialPageRoute<void>) last = route;
  }
}

class _DelayedAuth extends AuthService {
  int calls = 0;
  var pending = Completer<Map<String, dynamic>>();
  @override
  Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) {
    calls++;
    return pending.future;
  }

  @override
  Future<Map<String, dynamic>> requestPasswordReset({
    required String identifier,
  }) {
    calls++;
    return pending.future;
  }
}

void main() {
  testWidgets(
    'Pending login blocks duplicate submissions and retains input after failure',
    (tester) async {
      final service = _DelayedAuth();
      await tester.pumpWidget(
        MaterialApp(
          home: AuthScreen(
            page: AuthPage.login,
            service: service,
            navbar: (_) => const SizedBox.shrink(),
            footer: (_) => const SizedBox.shrink(),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField).first, 'test@example.com');
      await tester.enterText(find.byType(TextField).last, 'example-password');
      final submit = tester
          .widget<TextField>(find.byType(TextField).last)
          .onSubmitted!;
      submit('example-password');
      submit('example-password');
      await tester.pump();
      expect(service.calls, 1);
      expect(find.text('Logging in...'), findsOneWidget);
      service.pending.completeError(Exception('Unable to connect.'));
      await tester.pumpAndSettle();
      expect(find.text('Unable to connect.'), findsOneWidget);
      expect(find.text('test@example.com'), findsOneWidget);
      expect(find.text('Logging in...'), findsNothing);
    },
  );

  testWidgets('Resending a recovery code leaves the reset action idle', (
    tester,
  ) async {
    final service = _DelayedAuth();
    await tester.binding.setSurfaceSize(const Size(420, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ForgotPasswordScreen(service: service),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField).first, 'test@example.com');
    await tester.tap(find.text('Send recovery code'));
    await tester.pump();
    expect(find.text('Sending code...'), findsOneWidget);
    service.pending.complete({});
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 61));
    service.pending = Completer<Map<String, dynamic>>();
    await tester.tap(find.text('Resend recovery code'));
    await tester.pump();
    expect(find.text('Resending code...'), findsOneWidget);
    expect(find.text('Reset password'), findsOneWidget);
    service.pending.completeError(Exception('Try again later.'));
    await tester.pumpAndSettle();
    expect(find.text('Try again later.'), findsOneWidget);
    expect(service.calls, 2);
  });

  for (final theme in [AppTheme.darkTheme, AppTheme.lightTheme]) {
    testWidgets(
      '${theme.brightness} registration verification supports SMS and email without sending a code',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(320, 900));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: AuthScreen(
              page: AuthPage.register,
              service: _AcceptedLogin(),
              navbar: (_) => const SizedBox.shrink(),
              footer: (_) => const SizedBox.shrink(),
            ),
          ),
        );
        const inputs = [
          'Test',
          'User',
          'test@example.com',
          '09123456789',
          'example-password',
          'example-password',
        ];
        for (var i = 0; i < inputs.length; i++) {
          await tester.enterText(find.byType(TextField).at(i), inputs[i]);
        }
        for (final label in [
          'Create account',
          'Verify via SMS',
          'Verify via Email',
          'Verify later',
        ]) {
          final target = find.text(label);
          await Scrollable.ensureVisible(
            tester.element(target),
            alignment: 0.5,
          );
          await tester.pumpAndSettle();
          await tester.tap(target);
          await tester.pumpAndSettle();
        }
        expect(find.text('Welcome back'), findsOneWidget);
      },
    );
  }
  testWidgets('successful login routes to the workspace', (tester) async {
    final observer = _Destination();
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [observer],
        home: AuthScreen(
          page: AuthPage.login,
          service: _AcceptedLogin(),
          navbar: (_) => const SizedBox.shrink(),
          footer: (_) => const SizedBox.shrink(),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField).first, 'test@example.com');
    await tester.enterText(find.byType(TextField).last, 'example-password');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    // Inspect the pushed destination without starting authenticated data loads.
    expect(
      observer.last!.builder(tester.element(find.byType(AuthScreen))),
      isA<HomeScreen>(),
    );
  });

  testWidgets('submits credentials and shows the service error', (
    tester,
  ) async {
    final service = _RejectedLogin();
    await tester.pumpWidget(
      MaterialApp(
        home: AuthScreen(
          page: AuthPage.login,
          service: service,
          navbar: (_) => const SizedBox.shrink(),
          footer: (_) => const SizedBox.shrink(),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField).first, 'test@example.com');
    await tester.enterText(find.byType(TextField).last, 'wrong-password');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(service.identifierReceived, 'test@example.com');
    expect(service.passwordReceived, 'wrong-password');
    expect(
      find.text('Invalid email/contact number or password.'),
      findsOneWidget,
    );
  });

  for (final theme in [AppTheme.darkTheme, AppTheme.lightTheme]) {
    for (final width in [320.0, 768.0, 1440.0]) {
      testWidgets(
        '${theme.brightness} authentication routes and back actions at $width',
        (tester) async {
          await tester.binding.setSurfaceSize(Size(width, 900));
          addTearDown(() => tester.binding.setSurfaceSize(null));
          Future<void> tap(String label) async {
            final target = find.text(label).last;
            await Scrollable.ensureVisible(
              tester.element(target),
              alignment: 0.5,
            );
            await tester.pumpAndSettle();
            await tester.tap(target);
            await tester.pumpAndSettle();
          }

          await tester.pumpWidget(
            MaterialApp(theme: theme, home: const LandingScreen()),
          );
          await tester.pumpAndSettle();
          await tester.tap(
            find.descendant(
              of: find.byType(LandingNavbar),
              matching: find.text('Log in'),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Welcome back'), findsOneWidget);
          expect(find.byType(LandingDevicePreview), findsNothing);
          expect(
            find.text('Sample assessment'),
            width >= 1060 ? findsOneWidget : findsNothing,
          );
          await tap('Forgot password?');
          expect(find.text('Send recovery code'), findsOneWidget);
          await tap('Back to login');
          await tap('Register');
          expect(find.text('Create account'), findsOneWidget);
          await tap('Create account');
          expect(find.text('Please enter your first name.'), findsOneWidget);
          await tap('Log in');
          await tap('Back to Landing Page');
          expect(find.byType(LandingDevicePreview), findsOneWidget);
        },
      );
    }
  }
}
