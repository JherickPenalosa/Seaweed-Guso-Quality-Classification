import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app/theme.dart';
import 'package:frontend/widgets/common/error_message.dart';
import 'package:frontend/widgets/common/loading_state.dart';
import 'package:frontend/widgets/common/offline_banner.dart';
import 'package:frontend/widgets/common/skeleton_box.dart';
import 'package:frontend/widgets/common/status_banner.dart';
import 'package:frontend/widgets/common/warning_message.dart';

void main() {
  for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
    testWidgets(
      'Photo skeleton gives way to the first frame in ${theme.brightness}',
      (tester) async {
        Future<void> render(int? frame) => tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Center(
              child: SizedBox(
                width: 280,
                height: 150,
                child: Builder(
                  builder: (context) => skeletonImageFrame(
                    context,
                    const Text('Photo'),
                    frame,
                    false,
                  ),
                ),
              ),
            ),
          ),
        );
        await render(null);
        expect(tester.getSize(find.byType(SkeletonBox)), const Size(280, 150));
        expect(find.text('Photo'), findsNothing);
        await render(0);
        expect(find.byType(SkeletonBox), findsNothing);
        expect(find.text('Photo'), findsOneWidget);
      },
    );
    for (final width in [280.0, 850.0]) {
      testWidgets('Status actions at $width in ${theme.brightness}', (
        tester,
      ) async {
        var retries = 0, dismissals = 0, changes = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: SizedBox(
                  width: width,
                  child: Column(
                    children: [
                      OfflineBanner(onRetry: () => retries++),
                      ErrorMessage(
                        message: 'Upload failed',
                        onDismiss: () => dismissals++,
                      ),
                      WarningMessage(
                        title: 'Photo too dark',
                        message: 'Use even lighting and try another photo.',
                        actionLabel: 'Change photo',
                        onAction: () => changes++,
                      ),
                      const StatusBanner(
                        kind: StatusKind.success,
                        message: 'Saved',
                      ),
                      const StatusBanner(
                        kind: StatusKind.info,
                        message: 'Ready',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        for (final target in [
          find.text('Retry'),
          find.byTooltip('Dismiss'),
          find.text('Change photo'),
        ]) {
          await tester.ensureVisible(target);
          await tester.tap(target);
          await tester.pumpAndSettle();
        }
        expect([retries, dismissals, changes], [1, 1, 1]);
        expect(tester.takeException(), isNull);
      });
    }
  }
  testWidgets(
    'Reduced motion stops loading loops and retains measured progress',
    (tester) async {
      Widget page(bool reduced) => MaterialApp(
        home: Scaffold(
          body: MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: const Column(
              children: [
                LoadingState(title: 'Reading photo', compact: true),
                LoadingState(title: 'Uploading', progress: .42),
                SkeletonBox(),
              ],
            ),
          ),
        ),
      );
      await tester.pumpWidget(page(false));
      expect(find.byType(CircularProgressIndicator), findsNWidgets(2));
      await tester.pumpWidget(page(true));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.hourglass_empty_rounded), findsOneWidget);
      expect(find.text('Uploading 42%'), findsOneWidget);
      expect(
        tester
            .widget<CircularProgressIndicator>(
              find.byType(CircularProgressIndicator),
            )
            .value,
        .42,
      );
      await tester.pumpWidget(page(false));
      expect(tester.binding.hasScheduledFrame, isTrue);
    },
  );
}
