import 'package:frontend/services/save_confirmation.dart';
import 'package:http/http.dart' as http;
import 'package:frontend/app/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/models/classification_record.dart';
import 'package:frontend/models/classification_result.dart';
import 'package:frontend/providers/settings_provider.dart';
import 'package:frontend/widgets/classification/classification_report.dart';
import 'package:frontend/widgets/classification/result_actions.dart';
import 'package:provider/provider.dart';

void main() {
  test('Only a confirmed save for the active record counts as success', () {
    expect(
      saveConfirmationError(
        http.Response('{"is_saved":true,"classification_id":231}', 200),
        231,
      ),
      isNull,
    );
    for (final body in [
      '{}',
      'not json',
      '{"is_saved":false,"classification_id":231}',
      '{"is_saved":true,"classification_id":232}',
    ]) {
      expect(
        saveConfirmationError(http.Response(body, 200), 231),
        contains('Check History'),
      );
    }
    for (final status in [401, 403, 404, 429, 500, 503]) {
      final reason = saveConfirmationError(
        http.Response('{"detail":"private diagnostic"}', status),
        231,
      );
      expect(reason, isNotNull);
      expect(reason, isNot(contains('private diagnostic')));
    }
  });

  for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
    testWidgets('Saving and saved controls in ${theme.brightness}', (
      tester,
    ) async {
      var uploads = 0;
      Future<void> render(bool saving) => tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: SizedBox(
                width: 300,
                child: MediaQuery(
                  data: const MediaQueryData(disableAnimations: true),
                  child: ResultActions(
                    canSaveResult: true,
                    isSaving: saving,
                    isSaved: !saving,
                    onSave: () => fail('Unexpected duplicate save'),
                    onUploadNext: () => uploads++,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await render(true);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Saving to History...'), findsOneWidget);
      await tester.tap(find.text('Saving...'));
      await tester.tap(find.text('Next image'));
      expect(uploads, 0);
      await render(false);
      expect(find.text('Classification saved to History.'), findsOneWidget);
      await tester.tap(find.text('Saved'));
      await tester.tap(find.text('Next image'));
      expect(uploads, 1);
    });
  }

  testWidgets('Non-seaweed rejection explains why saving is unavailable', (
    tester,
  ) async {
    final result = ClassificationResult.fromApiResponse({
      'result': <String, dynamic>{'eligibility_status': 'not_seaweed'},
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ClassificationReport(result: result)),
      ),
    );
    expect(find.text('No seaweed detected'), findsOneWidget);
    expect(find.textContaining('cannot be saved to History'), findsOneWidget);
    expect(result.canSave, isFalse);
  });

  const snapshot = <String, dynamic>{
    'classification_id': 231,
    'species': 'KAPPAPHYCUS',
    'quality_grade': 'Fresh',
    'quality_confidence_percentage': 89.35,
    'model_name': 'mobilenet_v3_large_quality',
    'color': 'Green',
    'visual_texture': 'High detail',
    'image_quality': 'Good',
    'image_features': {
      'color': {
        'color_distribution': {'Green': 95.86, 'Blue': 4.14},
      },
      'image_quality': {'brightness': 113.12},
      'texture': {'edge_density_percentage': 32.15},
    },
  };

  ClassificationReport saved({bool legacy = false}) =>
      ClassificationReport.saved(
        SavedClassificationSummary.fromJson({
          'id': 231,
          'has_image': true,
          'file_name': 'sample.jpg',
          'model': snapshot['model_name'],
          'confidence': 89.35,
          'quality_grade': 'Fresh',
          if (!legacy) 'analysis_result': snapshot,
        }),
      );

  Widget page(SettingsProvider settings, Widget report, {ThemeData? theme}) =>
      ChangeNotifierProvider.value(
        value: settings,
        child: MaterialApp(
          theme: theme,
          home: Scaffold(body: SingleChildScrollView(child: report)),
        ),
      );

  for (final theme in [AppTheme.darkTheme, AppTheme.lightTheme]) {
    for (final history in [false, true]) {
      testWidgets(
        '${theme.brightness} report and visibility settings in ${history ? "History" : "Classify"}',
        (tester) async {
          final settings = SettingsProvider();
          final report = history
              ? saved()
              : ClassificationReport(
                  result: ClassificationResult.fromApiResponse({
                    'result': snapshot,
                  }),
                );
          await tester.pumpWidget(page(settings, report, theme: theme));
          for (final value in [
            'Fresh',
            '89.35%',
            'High detail',
            'Good',
            '95.86%',
            '4.14%',
            'KAPPAPHYCUS',
          ]) {
            expect(find.textContaining(value), findsWidgets);
          }
          final stats = find.text('Photo and texture statistics');
          await tester.ensureVisible(stats);
          await tester.pumpAndSettle();
          await tester.tap(stats);
          await tester.pumpAndSettle();
          expect(find.text('113.12'), findsOneWidget);
          expect(find.text('32.15%'), findsOneWidget);
          final about = find.text('About this assessment');
          await tester.ensureVisible(about);
          await tester.pumpAndSettle();
          await tester.tap(about);
          await tester.pumpAndSettle();
          expect(find.text('Guso'), findsOneWidget);
          expect(find.text('Kappaphycus spp.'), findsOneWidget);
          final location = find.text('Image location');
          expect(location, history ? findsOneWidget : findsNothing);
          if (history) {
            await tester.ensureVisible(location);
            await tester.pumpAndSettle();
            await tester.tap(location);
            await tester.pumpAndSettle();
            expect(find.text('sample.jpg\n/history/231/image'), findsOneWidget);
          }
          settings.setShowConfidence(false);
          settings.setShowImageQuality(false);
          await tester.pumpAndSettle();
          expect(find.textContaining('89.35%'), findsNothing);
          expect(find.text('Good'), findsNothing);
          expect(find.text('113.12'), findsNothing);
          expect(find.text('95.86%'), findsOneWidget);
        },
      );
    }
  }
  testWidgets('Older records keep grade without invented measurements', (
    tester,
  ) async {
    await tester.pumpWidget(page(SettingsProvider(), saved(legacy: true)));
    expect(find.text('Fresh'), findsOneWidget);
    expect(find.textContaining('older record'), findsOneWidget);
    expect(find.text('Image color distribution'), findsNothing);
  });

  for (final reason in [
    'This image does not appear to contain seaweed.',
    'Image content is uncertain.',
  ]) {
    testWidgets('Unverified upload: $reason', (tester) async {
      final result = ClassificationResult.fromApiResponse({
        'result': <String, dynamic>{
          'message': reason,
          'classification_id': null,
        },
      });
      var uploads = 0;
      await tester.pumpWidget(
        page(
          SettingsProvider(),
          SizedBox(
            width: 300,
            child: Column(
              children: [
                ClassificationReport(result: result),
                ResultActions(
                  canSaveResult: result.canSave,
                  onUploadNext: () => uploads++,
                  onSave: () => fail('Unexpected save'),
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text(reason), findsOneWidget);
      expect(find.textContaining('cannot be saved'), findsOneWidget);
      expect(find.text('Image characteristics'), findsNothing);
      expect(find.text('Save result'), findsNothing);
      await tester.tap(find.text('Save unavailable'));
      await tester.tap(find.text('Upload another image'));
      expect(uploads, 1);
    });
  }

  testWidgets('A failed save keeps the result available for retry', (
    tester,
  ) async {
    final result = ClassificationResult.fromApiResponse({'result': snapshot});
    var saves = 0;
    await tester.pumpWidget(
      page(
        SettingsProvider(),
        ResultActions(
          canSaveResult: result.canSave,
          saveFailed: true,
          saveError: 'Connection lost.',
          onUploadNext: () {},
          onSave: () => saves++,
        ),
      ),
    );
    expect(find.text('Connection lost.'), findsOneWidget);
    await tester.tap(find.text('Retry save'));
    expect(saves, 1);
  });
}
