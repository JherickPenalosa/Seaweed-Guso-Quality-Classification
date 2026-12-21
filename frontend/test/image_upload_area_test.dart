import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/models/selected_image.dart';
import 'package:frontend/widgets/classification/image_upload_area.dart';

void main() {
  for (final width in [280.0, 760.0]) {
    testWidgets('Upload preview follows selection at $width', (tester) async {
      final photo = SelectedImage(
        fileName: 'long-name-for-a-selected-guso-sample-photo.png',
        bytes: base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAAC0lEQVQYV2NgAAIAAAUAAarVyFEAAAAASUVORK5CYII=',
        ),
      );
      SelectedImage? selection = photo;
      Future<void> render({
        bool saving = false,
        bool analyzing = false,
        bool reduceMotion = false,
      }) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: width,
              child: MediaQuery(
                data: MediaQueryData(disableAnimations: reduceMotion),
                child: ImageUploadArea(
                  image: selection,
                  isSaving: saving,
                  isAnalyzing: analyzing,
                  onImageChanged: (value) => selection = value,
                ),
              ),
            ),
          ),
        ),
      );
      await render(saving: true);
      expect(find.text(photo.fileName), findsOneWidget);
      await tester.tap(find.text('Remove'));
      expect(selection, same(photo));
      expect(find.text('Analyzing your photo'), findsNothing);
      await render(analyzing: true);
      expect(find.text('Analyzing your photo'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 400));
      await render(analyzing: true, reduceMotion: true);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Analyzing your photo'), findsOneWidget);
      await tester.tap(find.text('Remove'));
      expect(selection, same(photo));
      await render();
      expect(find.text('Analyzing your photo'), findsNothing);
      await tester.tap(find.text('Remove'));
      expect(selection, isNull);
      await render();
      expect(find.text('Choose image'), findsOneWidget);
      expect(find.text('Change'), findsNothing);
    });
  }
}
