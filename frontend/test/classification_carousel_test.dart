import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/providers/connectivity_provider.dart';
import 'package:frontend/screens/classification/classification_screen.dart';
import 'package:provider/provider.dart';

void main() {
  for (final reduced in [false, true]) {
    testWidgets('Carousel rotation with reduced motion $reduced', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(Size(reduced ? 320 : 1250, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => ConnectivityProvider(),
          child: MaterialApp(
            home: Scaffold(
              body: MediaQuery(
                data: MediaQueryData(disableAnimations: reduced),
                child: const ClassificationScreen(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final controller = tester
          .widget<PageView>(find.byType(PageView))
          .controller!;
      final first = controller.page!;
      expect(find.text('Use even lighting'), findsOneWidget);
      await tester.pump(const Duration(seconds: 7));
      expect(controller.page, first);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(controller.page, reduced ? first : first + 1);
      if (!reduced) {
        await tester.tap(find.byTooltip('Pause slides'));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 9));
        expect(controller.page, first + 1);
      }
      await tester.tap(find.byTooltip('Previous slide'));
      await tester.pumpAndSettle();
      expect(controller.page, reduced ? first - 1 : first);
      if (!reduced) {
        await tester.tap(find.byTooltip('Play slides'));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 8));
        await tester.pumpAndSettle();
        expect(controller.page, first + 1);
      }
    });
  }
}
