import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soz_pratik/features/intake/application/intake_ai.dart';
import 'package:soz_pratik/features/intake/data/http_intake_client.dart';
import 'package:soz_pratik/features/intake/data/soz_session.dart';

void main() {
  const endpoint = 'https://soz.test/api/coach';

  test('follow-ups mint a session and send X-Soz-Session', () async {
    final seen = <http.BaseRequest>[];
    final client = HttpIntakeClient(
      coachEndpoint: Uri.parse(endpoint),
      createClient: () => MockClient.streaming((request, _) async {
        seen.add(request);
        final path = request.url.path;
        if (path.endsWith('/api/session')) {
          return http.StreamedResponse(
            _bytes({
              'token': 'session-token',
              'expiresAt': '2026-12-14T12:00:00.000Z',
            }),
            200,
          );
        }
        expect(request.headers['x-soz-session'], 'session-token');
        expect(request.headers.containsKey('x-coach-code'), isFalse);
        return http.StreamedResponse(
          _bytes({
            'questions': [
              'Telefonda en çok ne zor geliyor?',
              'Toplantıda bir cümle denemek ister misin?',
              'Bu hafta neye vakit ayırabilirsin?',
            ],
          }),
          200,
        );
      }),
    );

    final questions = await client.followups(
      locale: 'tr',
      payload: const {'scores': {}, 'note': '', 'followups': []},
    );
    expect(questions, hasLength(3));
    expect(seen.map((request) => request.url.path), [
      '/api/session',
      '/api/intake/followups',
    ]);
  });

  test('a missing model is unavailable and is not a narrative', () async {
    final client = HttpIntakeClient(
      coachEndpoint: Uri.parse(endpoint),
      session: SozSession(
        endpoint: Uri.parse(endpoint),
        createClient: () => MockClient.streaming(
          (request, _) async => http.StreamedResponse(
            _bytes({
              'token': 'session-token',
              'expiresAt': '2026-12-14T12:00:00.000Z',
            }),
            200,
          ),
        ),
      ),
      createClient: () => MockClient.streaming((request, _) async {
        if (request.url.path.endsWith('/api/session')) {
          return http.StreamedResponse(
            _bytes({
              'token': 'session-token',
              'expiresAt': '2026-12-14T12:00:00.000Z',
            }),
            200,
          );
        }
        return http.StreamedResponse(_bytes({'error': 'ai_unavailable'}), 503);
      }),
    );

    expect(
      () => client.analyze(
        locale: 'tr',
        payload: const {'scores': {}, 'note': '', 'followups': []},
      ),
      throwsA(
        isA<IntakeAiException>().having(
          (error) => error.failure,
          'failure',
          IntakeAiFailure.unavailable,
        ),
      ),
    );
  });

  test(
    'crisis follow-ups are empty and a bad session is sessionInvalid',
    () async {
      final crisis = HttpIntakeClient(
        coachEndpoint: Uri.parse(endpoint),
        createClient: () => MockClient.streaming((request, _) async {
          if (request.url.path.endsWith('/api/session')) {
            return http.StreamedResponse(
              _bytes({'token': 't', 'expiresAt': '2026-12-14T12:00:00.000Z'}),
              200,
            );
          }
          return http.StreamedResponse(_bytes({'crisis': true}), 200);
        }),
      );
      expect(await crisis.followups(locale: 'tr', payload: const {}), isEmpty);

      final denied = HttpIntakeClient(
        coachEndpoint: Uri.parse(endpoint),
        createClient: () => MockClient.streaming(
          (request, _) async =>
              http.StreamedResponse(_bytes({'error': 'session_invalid'}), 401),
        ),
      );
      expect(
        () =>
            denied.transcribe(wav: Uint8List.fromList([1, 2, 3]), locale: 'tr'),
        throwsA(
          isA<IntakeAiException>().having(
            (error) => error.failure,
            'failure',
            IntakeAiFailure.sessionInvalid,
          ),
        ),
      );
    },
  );

  test('api paths sit beside the coach route', () {
    final coach = Uri.parse(endpoint);
    expect(sozApiUri(coach, 'session').path, '/api/session');
    expect(sozApiUri(coach, 'intake/analyze').path, '/api/intake/analyze');
  });
}

Stream<List<int>> _bytes(Object body) =>
    Stream<List<int>>.value(utf8.encode(jsonEncode(body)));
