import 'package:mobile/widgets/common/busy_indicator.dart';

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/services/mobile_auth_service.dart';
import 'package:mobile/services/mobile_classification_api_service.dart';
import 'package:mobile/widgets/loading_skeleton.dart';

void main() {
  testWidgets('Reduced motion retains the progress label without spinning', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Center(
            child: SizedBox.square(
              dimension: 20,
              child: BusyIndicator(semanticsLabel: 'Logging in'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Logging in'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
  const auth = MobileAuthService();
  tearDown(auth.logout);
  test(
    'Login explains a connection failure without assuming offline status',
    () async {
      await http.runWithClient(() async {
        await expectLater(
          auth.login(identifier: 'demo', password: 'sample'),
          throwsA(
            isA<MobileAuthException>().having(
              (e) => e.message,
              'message',
              contains('Check your connection'),
            ),
          ),
        );
      }, () => MockClient((_) async => throw const SocketException('test')));
    },
  );
  test(
    'A 503 upload response is distinct from a rejected seaweed photo',
    () async {
      await http.runWithClient(
        () async {
          await auth.login(identifier: 'demo', password: 'sample');
          await expectLater(
            const MobileClassificationApiService().classifyImage(
              image: XFile('assets/images/seaweeds/kappaphycus.png'),
            ),
            throwsA(
              isA<MobileAuthException>()
                  .having((e) => e.statusCode, 'status', 503)
                  .having(
                    (e) => e.message,
                    'message',
                    contains('temporarily unavailable'),
                  ),
            ),
          );
        },
        () => MockClient(
          (request) async => request.url.path.endsWith('/login')
              ? http.Response('{"access_token":"test"}', 200)
              : http.Response('Service unavailable', 503),
        ),
      );
    },
  );
  testWidgets('Reduced motion photo skeleton retains size until decoded', (
    tester,
  ) async {
    Future<void> render(int? frame) => tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Center(
            child: Builder(
              builder: (context) => photoFrame(
                context,
                const SizedBox(width: 280, height: 160),
                frame,
                false,
              ),
            ),
          ),
        ),
      ),
    );
    await render(null);
    expect(tester.getSize(find.byType(SkeletonBox)), const Size(280, 160));
    await tester.pumpAndSettle();
    await render(0);
    expect(find.byType(SkeletonBox), findsNothing);
  });
}
