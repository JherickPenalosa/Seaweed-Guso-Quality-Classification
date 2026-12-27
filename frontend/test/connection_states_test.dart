import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/providers/connectivity_provider.dart';
import 'package:frontend/services/classification_service.dart';
import 'package:frontend/services/connectivity_service.dart';
import 'package:frontend/widgets/common/connection_notice.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

class _Network implements ConnectivityService {
  final events = StreamController<bool>.broadcast(sync: true);
  final initial = Completer<bool>();
  @override
  Stream<bool> get connectionStream => events.stream;
  @override
  Future<bool> hasConnection() => initial.future;
}

class _Request extends http.BaseRequest {
  _Request(this.response)
    : super('POST', Uri.parse('http://localhost/classifications/'));
  final Future<http.StreamedResponse> Function() response;
  int sends = 0;
  @override
  Future<http.StreamedResponse> send() {
    sends++;
    return response();
  }
}

void main() {
  testWidgets('Network changes preserve form input and ignore stale checks', (
    tester,
  ) async {
    final network = _Network();
    addTearDown(network.events.close);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ConnectivityProvider(connectivityService: network),
        child: MaterialApp(
          builder: (_, child) => ConnectionNotice(child: child!),
          home: const Scaffold(body: TextField()),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'draft');
    network.events.add(false);
    network.initial.complete(true);
    await tester.pumpAndSettle();
    expect(find.textContaining('browser is offline'), findsOneWidget);
    expect(find.text('draft'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.refresh_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Network connection restored.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Network connection restored.'), findsNothing);
    expect(find.text('draft'), findsOneWidget);
  });
  for (final (code, expected) in [
    (503, ClassificationFailureType.serviceUnavailable),
    (504, ClassificationFailureType.requestTimeout),
    (401, ClassificationFailureType.sessionExpired),
    (500, ClassificationFailureType.serverError),
    (413, ClassificationFailureType.invalidImage),
    (-1, ClassificationFailureType.unreachable),
    (-2, ClassificationFailureType.requestTimeout),
  ]) {
    test(
      'Classification failure $code is safe and never retries automatically',
      () async {
        final request = _Request(() async {
          if (code == -1) throw http.ClientException('private diagnostic');
          if (code == -2) {
            return http.StreamedResponse(
              StreamController<List<int>>().stream,
              200,
            );
          }
          return http.StreamedResponse(
            Stream.value('private diagnostic'.codeUnits),
            code,
          );
        });
        await expectLater(
          sendClassification(
            request,
            timeout: const Duration(milliseconds: 50),
          ),
          throwsA(
            isA<ClassificationServiceException>()
                .having((e) => e.type, 'type', expected)
                .having(
                  (e) => e.message,
                  'message',
                  isNot(contains('private diagnostic')),
                ),
          ),
        );
        expect(request.sends, 1);
      },
    );
  }
}
