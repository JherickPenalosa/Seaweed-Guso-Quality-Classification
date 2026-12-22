import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app/app.dart';
import 'package:mobile/screens/auth/login_screen.dart';
import 'package:mobile/screens/auth/register_screen.dart';
import 'package:mobile/screens/auth/welcome_screen.dart';

void main() {
  for (final login in [true, false]) {
    testWidgets('Welcome opens ${login ? "login" : "registration"}', (
      tester,
    ) async {
      tester.view.physicalSize = login
          ? const Size(390, 844)
          : const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const GusoMobileApp());
      expect(find.byType(WelcomeScreen), findsOneWidget);
      final button = find.text(login ? 'Log in' : 'Create account');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.byType(login ? LoginScreen : RegisterScreen), findsOneWidget);
    });
  }
  testWidgets('Login works on a small screen with the keyboard open', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    String? route;
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          onLoginSuccess: () => route = 'success',
          onBack: () => route = 'back',
          onRegister: () => route = 'register',
          onForgotPassword: () => route = 'recovery',
        ),
      ),
    );
    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tester.showKeyboard(find.byType(TextFormField).first);
    tester.view.viewInsets = const FakeViewPadding(bottom: 240);
    await tester.pumpAndSettle();
    await tap(find.byTooltip('Show password'));
    expect(
      tester.widget<EditableText>(find.byType(EditableText).last).obscureText,
      isFalse,
    );
    await tap(find.byTooltip('Hide password'));
    await tap(find.text('Log in'));
    expect(find.text('Email or contact number is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);
    expect(route, isNull);
    await tap(find.text('Forgot password?'));
    expect(route, 'recovery');
    await tap(find.text('Create account'));
    expect(route, 'register');
    await tap(find.byType(BackButton));
    expect(route, 'back');
  });
  testWidgets('Registration validates all fields on a small phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    var back = false;
    await tester.pumpWidget(
      MaterialApp(
        home: RegisterScreen(
          onRegistrationSuccess: (_, _) => fail('Unexpected registration'),
          onBack: () => back = true,
        ),
      ),
    );
    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Create account'));
    expect(
      find.text('Email is required for OTP verification.'),
      findsOneWidget,
    );
    expect(find.text('Contact number is required.'), findsOneWidget);
    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(6));
    tester.view.viewInsets = const FakeViewPadding(bottom: 240);
    await tester.enterText(fields.at(4), 'test-only');
    await tester.enterText(fields.last, 'different');
    await tap(find.byTooltip('Show password confirmation'));
    expect(
      tester.widget<EditableText>(find.byType(EditableText).last).obscureText,
      isFalse,
    );
    await tap(find.text('Create account'));
    expect(find.text('Passwords do not match.'), findsOneWidget);
    await tap(find.text('Log in'));
    expect(back, isTrue);
  });
}
