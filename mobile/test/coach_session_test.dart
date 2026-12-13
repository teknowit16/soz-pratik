import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soz_pratik/features/coach/coach.dart';
import 'package:soz_pratik/features/coach/data/coach_http_error.dart';

void main() {
  test('a session is minted once and again after it is dropped', () async {
    var mints = 0;
    final clock = DateTime.utc(2026, 12, 14);
    final client = HttpCoachSessionClient(
      endpoint: Uri.parse('https://soz.example.com/api/session'),
      clock: () => clock,
      createClient: () => MockClient((request) async {
        mints += 1;
        expect(request.method, 'POST');
        expect(request.url.path, '/api/session');
        return http.Response(
          jsonEncode({
            'token': 'tok-$mints',
            'expiresAt': clock.add(const Duration(hours: 2)).toIso8601String(),
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    final headers = <String, String>{};
    await client.stamp(headers);
    await client.stamp(headers);
    expect(mints, 1);
    expect(headers['X-Soz-Session'], 'tok-1');

    await client.invalidate();
    await client.stamp(headers);
    expect(mints, 2);
    expect(headers['X-Soz-Session'], 'tok-2');
  });

  test('a session near expiry is minted again', () async {
    var now = DateTime.utc(2026, 12, 14);
    var mints = 0;
    final client = HttpCoachSessionClient(
      endpoint: Uri.parse('https://soz.example.com/api/session'),
      clock: () => now,
      createClient: () => MockClient((request) async {
        mints += 1;
        return http.Response(
          jsonEncode({
            'token': 'tok-$mints',
            'expiresAt': now.add(const Duration(seconds: 30)).toIso8601String(),
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    final headers = <String, String>{};
    await client.stamp(headers);
    now = now.add(const Duration(seconds: 1));
    await client.stamp(headers);
    expect(mints, 2);
  });

  test(
    'session and busy failures stay distinct from an unavailable coach',
    () async {
      Stream<List<int>> body(String code) =>
          Stream.value(utf8.encode('{"error":"$code"}'));
      expect(
        await coachExceptionForStatus(401, body('session_invalid')),
        isA<CoachSessionInvalidException>(),
      );
      expect(
        await coachExceptionForStatus(503, body('coach_busy'), retryAfter: '9'),
        isA<CoachBusyException>().having(
          (error) => error.retryAfter,
          'retryAfter',
          const Duration(seconds: 9),
        ),
      );
      expect(
        await coachExceptionForStatus(503, body('ai_unavailable')),
        isA<CoachUnavailableException>(),
      );
    },
  );
}
