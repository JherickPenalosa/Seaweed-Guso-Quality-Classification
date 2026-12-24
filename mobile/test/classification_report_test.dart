import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/models/classification_record.dart';
import 'package:mobile/models/classification_result.dart';
import 'package:mobile/providers/settings_provider.dart';
import 'package:mobile/providers/classification_provider.dart';
import 'package:mobile/services/mobile_auth_service.dart';
import 'package:mobile/screens/history/history_detail_screen.dart';
import 'package:mobile/widgets/classification_report.dart';
import 'package:provider/provider.dart';

import 'classification_dashboard_test.dart'
    show TestPicker, PendingAnalysis, dashboard;

class ReportApi extends PendingAnalysis {
  int? saved;
  bool failSave = false;
  @override
  Future<Map<String, dynamic>> saveClassification({
    required int classificationId,
  }) async {
    if (failSave) throw const MobileAuthException('Connection interrupted.');
    saved = classificationId;
    return {};
  }
}

void main() {
  for (final status in ['not_seaweed', 'uncertain', 'other_seaweed']) {
    testWidgets('Rejected photo cannot be saved: $status', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final picker = TestPicker();
      final api = ReportApi();
      await tester.pumpWidget(dashboard(picker, api: api));
      Future<void> tap(String text) async {
        final target = find.text(text);
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      picker.result.complete(XFile('assets/images/seaweeds/kappaphycus.png'));
      await tap('Choose from gallery');
      api.result.complete({
        'result': {
          'eligibility_status': status,
          'classification_id': null,
          'quality_grade': null,
          'confidence': 0.0,
        },
      });
      await tap('Classify guso');
      final heading = switch (status) {
        'not_seaweed' => 'No seaweed detected',
        'other_seaweed' => 'Unsupported seaweed',
        _ => 'Image not verified',
      };
      expect(find.text(heading), findsOneWidget);
      expect(find.textContaining('cannot be saved to History'), findsOneWidget);
      expect(find.byType(ClassificationReport), findsNothing);
      expect(find.text('Save result'), findsNothing);
      expect(
        tester
            .element(find.text(heading))
            .read<ClassificationProvider>()
            .hasUnsavedResult,
        isFalse,
      );
      await tap('Choose another photo');
      expect(find.text(heading), findsNothing);
      expect(find.text('Take photo'), findsOneWidget);
      expect(api.saved, isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final light in [false, true]) {
    group(light ? 'Light reports' : 'Dark reports', () => _reportTests(light));
  }
}

void _reportTests(bool light) {
  testWidgets(
    'Live and stored reports show matching values and respect preferences',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const photo = 'assets/images/seaweeds/kappaphycus.png';
      const analysis = {
        'classification_id': 17,
        'species': 'KAPPAPHYCUS',
        'quality_grade': 'Fresh',
        'confidence': 0.8935,
        'image_quality': 'Good',
        'color': 'Green',
        'visual_texture': 'High detail',
        'image_features': {
          'color': {
            'color_distribution': {'blue': 4.14, 'green': 95.86},
            'analyzed_pixel_percentage': 98.34,
          },
          'image_quality': {
            'width': 480,
            'height': 640,
            'brightness': 113.12,
            'contrast': 50.27,
            'sharpness_score': 4449.29,
          },
          'texture': {
            'texture_variation': 25.39,
            'edge_density_percentage': 32.15,
          },
        },
      };
      final picker = TestPicker();
      final api = ReportApi();
      await tester.pumpWidget(dashboard(picker, api: api, light: light));
      Future<void> tap(String text) async {
        final target = find.text(text);
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      picker.result.complete(XFile(photo));
      await tap('Choose from gallery');
      api.result.complete({'result': analysis});
      await tap('Classify guso');
      Future<void> checkReport() async {
        expect(
          tester.widget<Text>(find.text('Fresh')).style!.color,
          ClassificationReport.gradeColor('Fresh', light: light),
        );
        for (final text in [
          'Fresh',
          'KAPPAPHYCUS',
          '95.86%',
          '4.14%',
          '113.12',
          '50.27',
          '4449.29',
          '25.39',
          '32.15%',
          'Good',
          'High detail',
        ]) {
          expect(find.text(text), findsOneWidget);
        }
        expect(find.textContaining('89.35%'), findsOneWidget);
        expect(find.byType(LinearProgressIndicator), findsNWidgets(3));
        final settings = tester
            .element(find.byType(ClassificationReport))
            .read<SettingsProvider>();
        settings.setShowConfidence(false);
        settings.setShowImageQuality(false);
        await tester.pumpAndSettle();
        expect(find.textContaining('89.35%'), findsNothing);
        expect(find.text('Good'), findsNothing);
        expect(find.text('113.12'), findsNothing);
        expect(find.text('32.15%'), findsOneWidget);
        expect(find.byType(LinearProgressIndicator), findsNWidgets(2));
      }

      await checkReport();
      final provider = tester
          .element(find.byType(ClassificationReport))
          .read<ClassificationProvider>();
      api.failSave = true;
      await tap('Save result');
      expect(find.text('Could not save result'), findsOneWidget);
      expect(find.text('Connection interrupted.'), findsOneWidget);
      expect(provider.hasUnsavedResult, isTrue);
      expect(api.saved, isNull);
      api.failSave = false;
      await tap('Retry save');
      expect(find.text('Saved to History'), findsOneWidget);
      expect(find.text('Could not save result'), findsNothing);
      expect(provider.hasUnsavedResult, isFalse);
      expect(api.saved, 17);
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(lightMode: light),
          child: MaterialApp(
            home: HistoryDetailScreen(
              record: ClassificationRecord(
                id: 17,
                imagePath: photo,
                createdAt: DateTime(2026),
                result: ClassificationResult.fromJson({
                  'analysis_result': analysis,
                }),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await checkReport();
    },
  );
  testWidgets('Older records omit missing scores and graphs', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => SettingsProvider(lightMode: light),
        child: MaterialApp(
          home: Scaffold(
            body: ClassificationReport(
              result: ClassificationResult.fromJson({
                'quality_grade': 'Regular',
              }),
            ),
          ),
        ),
      ),
    );
    expect(
      tester.widget<Text>(find.text('Regular')).style!.color,
      ClassificationReport.gradeColor('Regular', light: light),
    );
    expect(find.textContaining('No image measurements'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });
}
