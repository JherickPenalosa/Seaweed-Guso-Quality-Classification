import 'package:mobile/widgets/loading_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/models/classification_record.dart';
import 'package:mobile/models/classification_result.dart';
import 'package:mobile/providers/classification_provider.dart';
import 'package:mobile/providers/settings_provider.dart';
import 'package:mobile/screens/history/history_screen.dart';
import 'package:mobile/widgets/classification_report.dart';
import 'package:provider/provider.dart';

class TestHistory extends ClassificationProvider {
  @override
  final records = <ClassificationRecord>[];
  @override
  bool isLoadingHistory = false;
  int refreshes = 0;
  int clears = 0;
  @override
  Future<void> loadSavedHistory() async {
    refreshes++;
    clearHistoryError();
  }

  @override
  Future<bool> clearHistory() async {
    clears++;
    return true;
  }
}

void main() {
  for (final light in [false, true]) {
    group(light ? 'Light history' : 'Dark history', () => _tests(light));
  }
}

void _tests(bool light) {
  testWidgets('History distinguishes loading, failure, and empty records', (
    tester,
  ) async {
    var opened = false;
    final history = TestHistory()..isLoadingHistory = true;
    await tester.pumpWidget(
      screen(history, light, onClassify: () => opened = true),
    );
    expect(find.byType(HistorySkeleton), findsOneWidget);
    history.isLoadingHistory = false;
    history.setHistoryError('Connection interrupted');
    await tester.pumpAndSettle();
    expect(find.text('No saved results yet'), findsNothing);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(history.refreshes, 1);
    expect(find.text('No saved results yet'), findsOneWidget);
    await tester.tap(find.text('Go to Classify'));
    await tester.pumpAndSettle();
    expect(opened, isTrue);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(history.refreshes, 2);
  });

  testWidgets(
    'Small screen opens saved report and lets user cancel clearing history',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final history = TestHistory();
      history.records.add(
        ClassificationRecord(
          id: 15,
          imagePath: 'assets/images/seaweeds/kappaphycus.png',
          createdAt: DateTime(2026, 12, 22),
          result: ClassificationResult.fromJson({
            'species': 'KAPPAPHYCUS',
            'quality_grade': 'Fresh',
            'confidence': 0.89,
            'image_quality': 'Good',
          }),
        ),
      );
      await tester.pumpWidget(screen(history, light));
      expect(
        Theme.of(tester.element(find.text('Fresh'))).brightness,
        light ? Brightness.light : Brightness.dark,
      );
      expect(
        tester.widget<Text>(find.text('Fresh')).style!.color,
        ClassificationReport.gradeColor('Fresh', light: light),
      );
      expect(find.text('89.00% confidence'), findsOneWidget);
      final settings = tester
          .element(find.byType(HistoryScreen))
          .read<SettingsProvider>();
      settings.setShowConfidence(false);
      settings.setShowImageQuality(false);
      await tester.pump();
      expect(find.text('89.00% confidence'), findsNothing);
      expect(find.text('Photo quality: Good'), findsNothing);
      await tester.tap(find.text('Fresh'));
      await tester.pumpAndSettle();
      expect(find.byType(ClassificationReport), findsOneWidget);
      expect(find.text('Record #15'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('History options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear history'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(history.clears, 0);
      expect(find.text('Fresh'), findsOneWidget);
      await tester.tap(find.byTooltip('History options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear history'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete all'));
      await tester.pumpAndSettle();
      expect(history.clears, 1);
    },
  );
}

Widget screen(TestHistory history, bool light, {VoidCallback? onClassify}) =>
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ClassificationProvider>(create: (_) => history),
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(lightMode: light),
        ),
      ],
      child: MaterialApp(
        theme: ThemeData.dark(),
        home: HistoryScreen(onClassify: onClassify),
      ),
    );
