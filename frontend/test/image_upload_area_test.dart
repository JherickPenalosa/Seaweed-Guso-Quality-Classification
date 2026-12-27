import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/models/selected_image.dart';
import 'package:frontend/widgets/classification/image_upload_area.dart';

void main() {
  testWidgets(
    'Decode replacement before handing the original bytes to classification',
    (tester) async {
      final bytes = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAAC0lEQVQYV2NgAAIAAAUAAarVyFEAAAAASUVORK5CYII=',
      );
      final previous = SelectedImage(fileName: 'previous.png', bytes: bytes);
      final changes = <SelectedImage?>[];
      late Completer<void> done;
      var input = Uint8List.fromList([1, 2, 3]);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ImageUploadArea(
              image: previous,
              isSaving: false,
              onImageChanged: changes.add,
              onPickingChanged: (busy) {
                if (!busy) done.complete();
              },
              pickFiles: () async => FilePickerResult([
                PlatformFile(name: 'new.png', size: input.length, bytes: input),
              ]),
            ),
          ),
        ),
      );
      Future<void> change() async {
        await tester.runAsync(() async {
          done = Completer<void>();
          tester
              .widget<TextButton>(
                find.ancestor(
                  of: find.text('Change'),
                  matching: find.byWidgetPredicate((w) => w is TextButton),
                ),
              )
              .onPressed!();
          await done.future.timeout(const Duration(seconds: 5));
        });
        await tester.pumpAndSettle();
      }

      await change();
      expect(changes, isEmpty);
      expect(find.text('previous.png'), findsOneWidget);
      expect(find.textContaining('Could not open'), findsOneWidget);
      input = bytes;
      await change();
      expect(changes.single!.bytes, same(bytes));
      expect(changes.single!.fileName, 'new.png');
      expect(find.textContaining('Could not open'), findsNothing);
    },
  );

  testWidgets(
    'Picker handles cancel, empty and unsupported files without replacing the photo',
    (tester) async {
      final states = <bool>[];
      final changes = <SelectedImage?>[];
      var pending = Completer<FilePickerResult?>();
      var count = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ImageUploadArea(
              image: null,
              isSaving: false,
              onImageChanged: changes.add,
              onPickingChanged: states.add,
              pickFiles: () {
                count++;
                return pending.future;
              },
            ),
          ),
        ),
      );
      await tester.tap(find.text('Choose image'));
      await tester.pump();
      expect(find.text('Selecting photo...'), findsOneWidget);
      await tester.tap(find.text('Selecting photo...'));
      expect(count, 1);
      pending.complete(null);
      await tester.pumpAndSettle();
      expect(states, [true, false]);
      for (final (name, size, label) in [
        ('empty.jpg', 0, 'empty or unreadable'),
        ('note.txt', 1, 'Choose a PNG'),
      ]) {
        pending = Completer<FilePickerResult?>();
        await tester.tap(find.text('Choose image'));
        pending.complete(
          FilePickerResult([
            PlatformFile(name: name, size: size, bytes: Uint8List(size)),
          ]),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining(label), findsOneWidget);
        expect(find.text('Choose image'), findsOneWidget);
      }
      expect(changes, isEmpty);
      expect(states, [true, false, true, false, true, false]);
    },
  );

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
      expect(find.byType(AlignTransition), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 400));
      await render(analyzing: true, reduceMotion: true);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(AlignTransition), findsNothing);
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
