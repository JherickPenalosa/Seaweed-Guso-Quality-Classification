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
  testWidgets('Dashboard pages share guide margins', (tester) async {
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
        child: const MaterialApp(home: MainLayout()),
      ),
    );
    await tester.pumpAndSettle();
    for (final label in ['Classify', 'Seaweed Guide', 'Settings', 'History']) {
      await tester.tap(
        find.descendant(
          of: find.byType(AppSidebar),
          matching: find.text(label),
        ),
      );
      await tester.pumpAndSettle();
      final content = tester.widget<PageContent>(find.byType(PageContent));
      final rect = tester.getRect(find.byWidget(content.child));
      expect(rect.left, 280 + 64, reason: label);
      expect(rect.top, 32, reason: label);
      expect(rect.right, 1536 - 64, reason: label);
      if (label == 'Seaweed Guide') {
        final header = find.byType(GuideHeader);
        final original = tester.getRect(header);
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
          expect(tester.getRect(header), original);
          expect(find.text('Guso'), findsOneWidget);
          if (systemBack) {
            await tester.binding.handlePopRoute();
          } else {
            await tester.tap(find.text('Back to Seaweed Guide'));
          }
          await tester.pumpAndSettle();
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

  for (final width in [1440.0, 420.0]) {
    testWidgets('Browse saved records at $width', (tester) async {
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
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, update) {
                  return Row(
                    children: [
                      if (width > 1000 || selected == null)
                        AppSidebar(
                          selectedIndex: selected == null ? 0 : 2,
                          onMenuSelected: (_) {},
                          onRecordSelected: (id) => update(() => selected = id),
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
      await tester.tap(find.byTooltip('Refresh saved history'));
      await tester.pumpAndSettle();
      expect(history.loads, 2);
      expect(find.text('Saved classification #12'), findsOneWidget);
      await tester.tap(find.byTooltip('Delete saved classification'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Delete record #12'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Saved classification #12'), findsOneWidget);
    });
  }
}
