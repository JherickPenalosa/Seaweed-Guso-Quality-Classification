import 'package:flutter/services.dart';
import 'package:frontend/app/app.dart';
import 'package:frontend/app/theme.dart';

import 'dart:convert';

import 'package:frontend/models/selected_image.dart';
import 'package:frontend/widgets/classification/image_upload_area.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/models/classification_record.dart';
import 'package:frontend/providers/classification_provider.dart';
import 'package:frontend/providers/settings_provider.dart';
import 'package:frontend/providers/connectivity_provider.dart';
import 'package:frontend/widgets/layout/main_layout.dart';
import 'package:frontend/widgets/layout/page_content.dart';
import 'package:frontend/widgets/seaweed_guide/guide_page.dart';
import 'package:frontend/providers/seaweed_language_provider.dart';
import 'package:frontend/widgets/landing/landing_background.dart';
import 'package:frontend/screens/history/history_screen.dart';
import 'package:frontend/widgets/layout/app_sidebar.dart';
import 'package:provider/provider.dart';

class _History extends ClassificationProvider {
  int loads = 0;
  bool refreshFailed = false;
  @override
  String? get historyError =>
      refreshFailed ? 'Exception: private details' : null;
  @override
  Future<void> deleteSavedClassification(int classificationId) async =>
      throw Exception('private details');
  @override
  Future<void> loadSavedHistory() async {
    loads++;
    notifyListeners();
  }

  @override
  List<SavedClassificationSummary> get savedSummaries => [
    for (final id in [12, 11])
      SavedClassificationSummary.fromJson({
        'id': id,
        'quality_grade': id == 12 ? 'Fresh' : 'Poor',
        'file_name': 'sample$id.jpg',
        'confidence': 90,
      }),
  ];
}

class _RestoredHistory extends _History {
  @override
  List<SavedClassificationSummary> get savedSummaries =>
      loads == 0 ? const [] : super.savedSummaries;
}

void main() {
  testWidgets('History keeps the selected record across theme changes', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1500, 950));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsProvider();
    final history = _History();
    addTearDown(settings.dispose);
    addTearDown(history.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ClassificationProvider>.value(value: history),
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider(create: (_) => ConnectivityProvider()),
        ],
        child: const ThemedApp(home: MainLayout()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fresh'));
    await tester.pumpAndSettle();
    expect(find.text('Saved classification #12'), findsOneWidget);
    await tester.tap(find.text('sample11.jpg'));
    await tester.pumpAndSettle();
    expect(find.text('Saved classification #11'), findsOneWidget);
    final loads = history.loads;
    await settings.setThemeMode(ThemeMode.light);
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Saved classification #11')))
          .brightness,
      Brightness.light,
    );
    expect(find.byType(HistoryScreen), findsOneWidget);
    for (final size in const [
      Size(320, 568),
      Size(1000, 600),
      Size(1500, 950),
    ]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpAndSettle();
      expect(find.text('Saved classification #11'), findsOneWidget);
    }
    expect(history.loads, loads);
  });
  testWidgets(
    'Resizing across the drawer breakpoint preserves the selected photo',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.binding.setSurfaceSize(const Size(1440, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final history = _RestoredHistory();
      addTearDown(history.dispose);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ClassificationProvider>.value(
              value: history,
            ),
            ChangeNotifierProvider(create: (_) => SettingsProvider()),
            ChangeNotifierProvider(create: (_) => ConnectivityProvider()),
          ],
          child: const ThemedApp(home: MainLayout()),
        ),
      );
      await tester.pumpAndSettle();
      final upload = find.byType(ImageUploadArea);
      final image = SelectedImage(
        fileName: 'guso.png',
        bytes: base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
        ),
      );
      tester.widget<ImageUploadArea>(upload).onImageChanged(image);
      await tester.pumpAndSettle();

      for (final mode in [ThemeMode.dark, ThemeMode.light]) {
        await tester
            .element(upload)
            .read<SettingsProvider>()
            .setThemeMode(mode);
        await tester.pumpAndSettle();
        for (final size in const [
          Size(999, 600),
          Size(320, 568),
          Size(1000, 600),
          Size(1440, 900),
        ]) {
          await tester.binding.setSurfaceSize(size);
          await tester.pumpAndSettle();
          expect(
            tester.widget<ImageUploadArea>(upload).image,
            same(image),
            reason: '$size in $mode',
          );
          expect(
            find.byType(AppBar),
            size.width < 1000 ? findsOneWidget : findsNothing,
          );
        }
      }
      expect(history.loads, 1);
    },
  );
  testWidgets(
    'Changing appearance keeps the selected photo and saved records',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.binding.setSurfaceSize(const Size(1440, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final history = _RestoredHistory();
      addTearDown(history.dispose);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ClassificationProvider>.value(
              value: history,
            ),
            ChangeNotifierProvider(create: (_) => SettingsProvider()),
            ChangeNotifierProvider(create: (_) => ConnectivityProvider()),
          ],
          child: const ThemedApp(home: MainLayout()),
        ),
      );
      await tester.pumpAndSettle();
      final upload = find.byType(ImageUploadArea);
      final image = SelectedImage(
        fileName: 'guso.png',
        bytes: base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
        ),
      );
      tester.widget<ImageUploadArea>(upload).onImageChanged(image);
      await tester.pumpAndSettle();
      for (final label in ['Settings', 'Light', 'Classify']) {
        await tester.tap(
          label == 'Light'
              ? find.text(label)
              : find.descendant(
                  of: find.byType(AppSidebar),
                  matching: find.text(label),
                ),
        );
        await tester.pumpAndSettle();
      }
      expect(tester.widget<ImageUploadArea>(upload).image, same(image));
      expect(Theme.of(tester.element(upload)).brightness, Brightness.light);
      expect(
        Theme.of(tester.element(find.byType(AppSidebar))).brightness,
        Brightness.light,
      );
      expect(history.loads, 1);
      expect(find.text('Poor'), findsOneWidget);
    },
  );

  testWidgets('Dashboard pages share margins and report their URLs', (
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

    await tester.binding.setSurfaceSize(const Size(1536, 850));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ClassificationProvider>.value(
            value: _History(),
          ),
          ChangeNotifierProvider(create: (_) => ConnectivityProvider()),
          ChangeNotifierProvider(create: (_) => SettingsProvider()),
          ChangeNotifierProvider(create: (_) => SeaweedLanguageProvider()),
        ],
        child: const ThemedApp(home: MainLayout()),
      ),
    );
    await tester.pumpAndSettle();
    expect(url, '/classify');
    for (final label in ['Classify', 'Seaweed Guide', 'Settings', 'History']) {
      await tester.tap(
        find.descendant(
          of: find.byType(AppSidebar),
          matching: find.text(label),
        ),
      );
      await tester.pumpAndSettle();
      expect(url, '/${label.toLowerCase().replaceAll(' ', '-')}');
      final content = tester.widget<PageContent>(find.byType(PageContent));
      final rect = tester.getRect(find.byWidget(content.child));
      expect(rect.left, 280 + 64, reason: label);
      expect(rect.top, 32, reason: label);
      expect(rect.right, 1536 - 64, reason: label);
      if (label == 'Seaweed Guide') {
        final header = find.byType(GuideHeader);
        final original = tester.getRect(header);
        SharedPreferences.setMockInitialValues({});
        final settings = tester.element(header).read<SettingsProvider>();
        await tester.enterText(find.byType(TextField), 'guso');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Bisaya'));
        await tester.pumpAndSettle();
        for (final systemBack in [true, false]) {
          final details = find.text('View details');
          await tester.ensureVisible(details);
          await tester.pumpAndSettle();
          final offset = tester.getTopLeft(details);
          await tester.tap(details);
          await tester.pumpAndSettle();
          expect(find.byType(AppSidebar), findsOneWidget);
          expect(url, '/seaweed-guide/kappaphycus');
          await settings.setThemeMode(
            systemBack ? ThemeMode.light : ThemeMode.dark,
          );
          await tester.pumpAndSettle();
          expect(
            Theme.of(tester.element(header)).brightness,
            systemBack ? Brightness.light : Brightness.dark,
          );
          expect(tester.getRect(header), original);
          expect(find.text('Guso'), findsOneWidget);
          if (systemBack) {
            await tester.binding.handlePopRoute();
          } else {
            await tester.tap(find.text('Back to Seaweed Guide'));
          }
          await tester.pumpAndSettle();
          expect(url, '/seaweed-guide');
          expect(find.text('guso'), findsOneWidget);
          expect(find.text('Guso'), findsOneWidget);
          expect(tester.getTopLeft(details), offset);
        }
      }
    }
  });

  testWidgets(
    'Dashboard fills the viewport and restores shortcuts on startup',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1440, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      for (var session = 0; session < 2; session++) {
        final history = _RestoredHistory();
        await tester.pumpWidget(
          MultiProvider(
            key: ValueKey(session),
            providers: [
              ChangeNotifierProvider<ClassificationProvider>.value(
                value: history,
              ),
              ChangeNotifierProvider(create: (_) => ConnectivityProvider()),
            ],
            child: const MaterialApp(home: MainLayout()),
          ),
        );
        await tester.pumpAndSettle();
        expect(history.loads, 1);
        expect(find.text('Poor'), findsOneWidget);
        expect(tester.getSize(find.byType(LandingBackground)).height, 1000);
        expect(
          tester.getTopLeft(find.text('Log out')).dy,
          greaterThan(tester.getTopLeft(find.text('Settings')).dy),
        );
        await tester.tap(find.text('Log out'));
        await tester.pumpAndSettle();
        expect(find.text('Log out of gUSo?'), findsOneWidget);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(find.text('Choose image'), findsOneWidget);
      }
    },
  );

  for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
    for (final width in [1440.0, 420.0]) {
      testWidgets('Browse saved records at $width in ${theme.brightness}', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(Size(width, 850));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final history = _History();
        int? selected;
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<ClassificationProvider>.value(
                value: history,
              ),
              ChangeNotifierProvider(create: (_) => SettingsProvider()),
            ],
            child: MaterialApp(
              theme: theme,
              home: Scaffold(
                body: StatefulBuilder(
                  builder: (context, update) {
                    return Row(
                      children: [
                        if (width > 1000 || selected == null)
                          AppSidebar(
                            selectedIndex: selected == null ? 0 : 2,
                            onMenuSelected: (_) {},
                            onRecordSelected: (id) =>
                                update(() => selected = id),
                          ),
                        if (selected != null)
                          Expanded(
                            child: HistoryScreen(initialRecordId: selected),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Poor'));
        await tester.pumpAndSettle();
        expect(find.text('Saved records'), findsOneWidget);
        expect(find.text('Saved classification #11'), findsOneWidget);
        await tester.tap(find.text('sample12.jpg'));
        await tester.pumpAndSettle();
        expect(find.text('Saved classification #12'), findsOneWidget);
        history.refreshFailed = true;
        await tester.tap(find.byTooltip('Refresh saved history'));
        await tester.pumpAndSettle();
        expect(history.loads, 2);
        expect(find.text('History could not refresh'), findsOneWidget);
        history.refreshFailed = false;
        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();
        expect(find.text('History could not refresh'), findsNothing);
        expect(find.text('Saved classification #12'), findsOneWidget);
        await tester.tap(find.byTooltip('Delete saved classification'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Delete record #12'), findsOneWidget);
        expect(
          Theme.of(tester.element(find.byType(AlertDialog))).brightness,
          theme.brightness,
        );
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(find.text('Saved classification #12'), findsOneWidget);
        await tester.tap(find.byTooltip('Delete saved classification'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete record'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Could not confirm deletion'),
          findsOneWidget,
        );
        expect(find.textContaining('private details'), findsNothing);
        expect(find.text('Saved classification #12'), findsOneWidget);
      });
    }
  }
}
