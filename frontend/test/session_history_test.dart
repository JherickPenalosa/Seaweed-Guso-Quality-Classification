import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app/app.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/widgets/landing/landing_background.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  testWidgets(
    'Restoring a session fills the sidebar from the validation response',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1440, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final previous = SharedPreferencesAsyncPlatform.instance;
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData({
            'guso_access_token': 'test-session',
          });
      addTearDown(() async {
        await AuthService.clearSession();
        SharedPreferencesAsyncPlatform.instance = previous;
      });
      var requests = 0;
      await http.runWithClient(
        () async {
          await tester.pumpWidget(const GusoApp());
          await tester.pumpAndSettle();
          expect(find.text('Choose image'), findsOneWidget);
          expect(find.textContaining('#233'), findsOneWidget);
          expect(find.text('No saved records yet'), findsNothing);
          expect(requests, 1);
          expect(tester.getSize(find.byType(LandingBackground)).height, 1000);
        },
        () => MockClient((request) async {
          expect(request.url.path, '/history/me');
          expect(request.headers['Authorization'], 'Bearer test-session');
          requests++;
          return http.Response(
            '{"records":[{"id":233,"quality_grade":"Fresh","confidence":89.35}]}',
            200,
          );
        }),
      );
    },
  );
}
