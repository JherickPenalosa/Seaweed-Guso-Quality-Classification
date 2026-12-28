import 'package:shared_preferences/shared_preferences.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/providers/auth_provider.dart';
import 'package:mobile/widgets/layout/main_layout.dart';
import 'package:mobile/providers/classification_provider.dart';
import 'package:mobile/providers/settings_provider.dart';
import 'package:mobile/screens/classification/classification_screen.dart';
import 'package:mobile/services/mobile_auth_service.dart';
import 'package:mobile/services/mobile_classification_api_service.dart';
import 'package:provider/provider.dart';

class PendingAnalysis extends MobileClassificationApiService {
  var result = Completer<Map<String, dynamic>>();
  @override
  Future<Map<String, dynamic>> classifyImage({required XFile image}) =>
      result.future;
}

class TestPicker implements ImagePicker {
  ImageSource? source;
  final result = Completer<XFile?>();
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #pickImage) {
      source = invocation.namedArguments[#source] as ImageSource;
      return result.future;
    }
    return super.noSuchMethod(invocation);
  }
}

Widget dashboard(
  TestPicker picker, {
  MobileClassificationApiService api = const MobileClassificationApiService(),
  bool light = false,
  bool active = true,
  bool reduce = false,
}) => MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => ClassificationProvider()),
    ChangeNotifierProvider(create: (_) => AuthProvider()),
    ChangeNotifierProvider(create: (_) => SettingsProvider(lightMode: light)),
  ],
  child: MaterialApp(
    theme: ThemeData.dark(),
    home: TickerMode(
      enabled: active,
      child: MediaQuery(
        data: MediaQueryData(disableAnimations: reduce),
        child: ClassificationScreen(imagePicker: picker, api: api),
      ),
    ),
  ),
);

void main() {
  for (final light in [false, true]) {
    for (final capture in [true, false]) {
      testWidgets('Camera from Guide, light = $light, captured = $capture', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final picker = TestPicker();
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => ClassificationProvider()),
              ChangeNotifierProvider(create: (_) => AuthProvider()),
              ChangeNotifierProvider(
                create: (_) => SettingsProvider(lightMode: light),
              ),
            ],
            child: MaterialApp(home: MainLayout(imagePicker: picker)),
          ),
        );
        await tester.tap(find.text('Guide'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Take photo'));
        await tester.pump();
        expect(picker.source, ImageSource.camera);
        picker.result.complete(
          capture ? XFile('assets/images/seaweeds/kappaphycus.png') : null,
        );
        await tester.pumpAndSettle();
        expect(
          find.text(capture ? 'Classify guso' : 'Seaweed Guide'),
          findsOneWidget,
        );
        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  testWidgets(
    'Changing appearance keeps the tab and protects unsaved results',
    (tester) async {
      final picker = TestPicker();
      SharedPreferences.setMockInitialValues({});
      final results = ClassificationProvider();
      final settings = SettingsProvider();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => results),
            ChangeNotifierProvider(create: (_) => AuthProvider()),
            ChangeNotifierProvider(create: (_) => settings),
          ],
          child: MaterialApp(
            theme: ThemeData.dark(),
            home: MainLayout(imagePicker: picker),
          ),
        ),
      );
      final camera = find.byTooltip('Take photo');
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Light mode'));
      await tester.pumpAndSettle();
      expect(find.text('Appearance'), findsOneWidget);
      expect(Theme.of(tester.element(camera)).brightness, Brightness.light);
      await tester.tap(find.text('Classify'));
      await tester.pumpAndSettle();
      results.setUnsavedResult(true);
      for (final action in [camera, find.text('History')]) {
        await tester.tap(action);
        await tester.pumpAndSettle();
        expect(find.text('Discard classification?'), findsOneWidget);
        await tester.tap(find.text('Stay'));
        await tester.pumpAndSettle();
        expect(results.hasUnsavedResult, isTrue);
        expect(picker.source, isNull);
      }
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final light in [false, true]) {
    testWidgets(
      'Preview actions align and lock during analysis, light = $light',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final picker = TestPicker();
        final api = PendingAnalysis();
        await tester.pumpWidget(dashboard(picker, api: api, light: light));
        final brightness = light ? Brightness.light : Brightness.dark;
        expect(
          Theme.of(tester.element(find.text('Take photo'))).brightness,
          brightness,
        );
        Future<void> tap(String text) async {
          final target = find.text(text);
          await tester.ensureVisible(target);
          await tester.pumpAndSettle();
          await tester.tap(target);
          await tester.pump();
        }

        await tap('Choose from gallery');
        picker.result.complete(XFile('assets/images/seaweeds/kappaphycus.png'));
        await tester.pumpAndSettle();
        expect(find.text('Ready for classification'), findsOneWidget);
        expect(
          Theme.of(tester.element(find.text('Remove'))).brightness,
          brightness,
        );
        final buttons = find.bySubtype<OutlinedButton>();
        expect(tester.getSize(buttons.first), tester.getSize(buttons.last));
        expect(
          tester.getTopLeft(buttons.first).dy,
          tester.getTopLeft(buttons.last).dy,
        );
        await tap('Classify guso');
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text('Ready for classification'), findsNothing);
        expect(
          tester
              .widgetList<OutlinedButton>(buttons)
              .every((button) => !button.enabled),
          isTrue,
        );
        expect(
          tester
              .widget<ElevatedButton>(find.bySubtype<ElevatedButton>())
              .enabled,
          isFalse,
        );
        api.result.completeError(const MobileAuthException('Try again'));
        await tester.pumpAndSettle();
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.text('Try again'), findsOneWidget);
        expect(find.text('Retry classification'), findsOneWidget);
        api.result = Completer<Map<String, dynamic>>();
        await tap('Retry classification');
        expect(find.text('Could not classify photo'), findsNothing);
        expect(find.text('Analyzing...'), findsOneWidget);
        api.result.completeError(
          const MobileAuthException('Connection interrupted'),
        );
        await tester.pumpAndSettle();
        await tap('Remove');
        expect(find.text('Take photo'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
  for (final source in ImageSource.values) {
    testWidgets('Only the selected source spins for $source', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final picker = TestPicker();
      await tester.pumpWidget(dashboard(picker));
      final target = find.text(
        source == ImageSource.gallery ? 'Choose from gallery' : 'Take photo',
      );
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pump();
      expect(picker.source, source);
      expect(
        tester
            .widget<CircularProgressIndicator>(
              find.byType(CircularProgressIndicator),
            )
            .semanticsLabel,
        source == ImageSource.camera ? 'Opening camera' : 'Opening gallery',
      );
      expect(
        tester.widget<ElevatedButton>(find.bySubtype<ElevatedButton>()).enabled,
        isFalse,
      );
      expect(
        tester.widget<OutlinedButton>(find.bySubtype<OutlinedButton>()).enabled,
        isFalse,
      );
      picker.result.complete(null);
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(
        tester.widget<ElevatedButton>(find.bySubtype<ElevatedButton>()).enabled,
        isTrue,
      );
      expect(
        tester.widget<OutlinedButton>(find.bySubtype<OutlinedButton>()).enabled,
        isTrue,
      );
      await tester.pumpWidget(const SizedBox());
    });
  }
  testWidgets(
    'Carousel rotates at eight seconds and respects inactive tabs and reduced motion',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final picker = TestPicker();
      await tester.pumpWidget(dashboard(picker));
      await tester.pumpAndSettle();
      final controller = tester
          .widget<PageView>(find.byType(PageView))
          .controller!;
      await tester.pump(const Duration(seconds: 7));
      expect(controller.page, 0);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(controller.page, 1);
      await tester.pumpWidget(dashboard(picker, active: false));
      await tester.pump(const Duration(seconds: 9));
      await tester.pumpWidget(dashboard(picker, reduce: true));
      await tester.pump(const Duration(seconds: 9));
      await tester.pumpAndSettle();
      expect(controller.page, 1);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('Greeting follows the signed-in session', (tester) async {
    const service = MobileAuthService();
    addTearDown(service.logout);
    await http.runWithClient(
      () => service.login(
        identifier: 'sample@example.org',
        password: 'test-only',
      ),
      () => MockClient(
        (_) async => http.Response(
          '{"access_token":"test","user":{"full_name":"Alex Sample"}}',
          200,
        ),
      ),
    );
    await tester.pumpWidget(dashboard(TestPicker()));
    expect(find.text('Welcome back, Alex'), findsOneWidget);
    service.logout();
    expect(MobileAuthService.firstName, isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
