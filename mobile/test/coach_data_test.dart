import 'dart:async';
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/features/coach/coach.dart';
import 'package:soz_pratik/features/journey/journey.dart';

final _endpoint = Uri.parse('https://soz.example.com/api/coach');

CoachRequest _request({
  CoachMode mode = CoachMode.roleplay,
  String locale = 'en',
  List<CoachTurn>? messages,
}) => CoachRequest(
  locale: locale,
  mode: mode,
  scenario: mode == CoachMode.roleplay ? RoleplayScenario.cafe : null,
  goal: 'Order a drink',
  focus: 'Easy onset',
  sceneAlt: 'A park picnic',
  scenePrompts: const ['Who is there?'],
  messages:
      messages ??
      (mode == CoachMode.sceneQuestions
          ? const []
          : const [
              CoachTurn(CoachRole.partner, 'Hi! What would you like?'),
              CoachTurn(CoachRole.user, 'A tea, please.'),
            ]),
);

http.StreamedResponse _json(
  Object body, {
  int status = 200,
  Map<String, String> headers = const {},
}) {
  final bytes = utf8.encode(body is String ? body : jsonEncode(body));
  return http.StreamedResponse(
    Stream.value(bytes),
    status,
    contentLength: bytes.length,
    headers: {'content-type': 'application/json; charset=utf-8', ...headers},
  );
}

HttpCoachRepository _repository(
  Future<http.StreamedResponse> Function(http.BaseRequest, List<int>) handler, {
  Duration timeout = const Duration(seconds: 5),
  CoachSessionClient? sessions,
}) => HttpCoachRepository(
  endpoint: _endpoint,
  timeout: timeout,
  sessions: sessions,
  createClient: () => MockClient.streaming((request, stream) async {
    final body = await stream.expand((chunk) => chunk).toList();
    return handler(request, body);
  }),
);

void main() {
  group('HttpCoachRepository', () {
    test('attaches the session and mints again once after 401', () async {
      final sessions = MemoryCoachSessionClient();
      final seen = <String>[];
      var calls = 0;
      final reply = await _repository((request, _) async {
        calls += 1;
        seen.add(request.headers['x-soz-session'] ?? '');
        if (calls == 1) {
          return _json({'error': 'session_invalid'}, status: 401);
        }
        return _json({'reply': 'Tamam.', 'source': 'grok'});
      }, sessions: sessions).send(_request());

      expect(reply.text, 'Tamam.');
      expect(calls, 2);
      expect(sessions.invalidations, 1);
      expect(seen, ['test-session', 'test-session-1']);
    });

    test('a second rejected session is not retried again', () async {
      final sessions = MemoryCoachSessionClient();
      var calls = 0;
      final future = _repository((request, _) async {
        calls += 1;
        return _json({'error': 'session_invalid'}, status: 401);
      }, sessions: sessions).send(_request());
      await expectLater(future, throwsA(isA<CoachSessionInvalidException>()));
      expect(calls, 2);
      expect(sessions.invalidations, 1);
    });

    test('coach_busy keeps the server retry delay', () async {
      final future = _repository(
        (_, _) async => _json(
          {'error': 'coach_busy'},
          status: 503,
          headers: {'retry-after': '12'},
        ),
      ).send(_request());
      await expectLater(
        future,
        throwsA(
          isA<CoachBusyException>().having(
            (error) => error.retryAfter,
            'retryAfter',
            const Duration(seconds: 12),
          ),
        ),
      );
    });

    test('posts the contract body and parses a reply', () async {
      late http.BaseRequest seen;
      late Map<String, Object?> sent;
      final reply = await _repository((request, body) async {
        seen = request;
        sent = jsonDecode(utf8.decode(body)) as Map<String, Object?>;
        return _json({'reply': 'Of course!', 'source': 'grok'});
      }).send(_request());

      expect(seen.method, 'POST');
      expect(seen.url, _endpoint);
      expect(seen.headers['Content-Type'], 'application/json');
      expect(sent, {
        'locale': 'en',
        'mode': 'roleplay',
        'scenario': 'cafe',
        'goal': 'Order a drink',
        'focus': 'Easy onset',
        'messages': [
          {'role': 'assistant', 'text': 'Hi! What would you like?'},
          {'role': 'user', 'text': 'A tea, please.'},
        ],
      });
      expect(reply.text, 'Of course!');
      expect(reply.source, CoachSource.grok);
      expect(reply.safety, isNull);
    });

    test('sceneQuestions sends the scene and returns questions', () async {
      late Map<String, Object?> sent;
      final reply = await _repository((request, body) async {
        sent = jsonDecode(utf8.decode(body)) as Map<String, Object?>;
        return _json({
          'reply': 'Try these.',
          'source': 'safety',
          'questions': ['A?', 'B?'],
        });
      }).send(_request(mode: CoachMode.sceneQuestions));

      expect(sent['mode'], 'sceneQuestions');
      expect(sent['scene'], {
        'alt': 'A park picnic',
        'prompts': ['Who is there?'],
      });
      expect(sent['messages'], isEmpty);
      expect(reply.questions, ['A?', 'B?']);
      expect(reply.source, CoachSource.safety);
    });

    test('maps a crisis reply', () async {
      final reply = await _repository(
        (_, _) async => _json({
          'reply': 'Please call 112.',
          'source': 'safety',
          'safety': 'crisis',
        }),
      ).send(_request());
      expect(reply.safety, CoachSafety.crisis);
    });

    test('429 carries Retry-After', () async {
      final repository = _repository(
        (_, _) async => _json(
          {'error': 'rate_limited'},
          status: 429,
          headers: {'retry-after': '17'},
        ),
      );
      await expectLater(
        repository.send(_request()),
        throwsA(
          isA<CoachRateLimitedException>().having(
            (e) => e.retryAfter,
            'retryAfter',
            const Duration(seconds: 17),
          ),
        ),
      );
    });

    test('429 without a usable Retry-After uses a bounded default', () async {
      for (final header in <String?>[null, 'soon', '0', '-4']) {
        final repository = _repository(
          (_, _) async => _json(
            {'error': 'rate_limited'},
            status: 429,
            headers: {'retry-after': ?header},
          ),
        );
        await expectLater(
          repository.send(_request()),
          throwsA(
            isA<CoachRateLimitedException>().having(
              (e) => e.retryAfter,
              'retryAfter',
              const Duration(seconds: 30),
            ),
          ),
        );
      }
    });

    test('Retry-After is capped', () async {
      final repository = _repository(
        (_, _) async => _json(
          {'error': 'rate_limited'},
          status: 429,
          headers: {'retry-after': '86400'},
        ),
      );
      await expectLater(
        repository.send(_request()),
        throwsA(
          isA<CoachRateLimitedException>().having(
            (e) => e.retryAfter,
            'retryAfter',
            const Duration(minutes: 5),
          ),
        ),
      );
    });

    test('a request that never completes times out as a network error', () {
      final never = Completer<http.StreamedResponse>();
      final repository = _repository(
        (_, _) => never.future,
        timeout: const Duration(milliseconds: 30),
      );
      expect(
        repository.send(_request()),
        throwsA(isA<CoachNetworkException>()),
      );
    });

    test('connection failures and 5xx are network errors', () async {
      await expectLater(
        _repository((_, _) async => throw http.ClientException('offline'))
            .send(_request()),
        throwsA(isA<CoachNetworkException>()),
      );
      await expectLater(
        _repository((_, _) async => _json({'error': 'internal'}, status: 502))
            .send(_request()),
        throwsA(isA<CoachNetworkException>()),
      );
      await expectLater(
        _repository(
          (_, _) async => _json({'error': 'ai_unavailable'}, status: 503),
        ).send(_request()),
        throwsA(isA<CoachUnavailableException>()),
      );
    });

    test('other 4xx are invalid', () async {
      await expectLater(
        _repository(
          (_, _) async => _json({'error': 'invalid_request'}, status: 400),
        ).send(_request()),
        throwsA(isA<CoachInvalidException>()),
      );
    });

    test('malformed bodies are invalid', () async {
      final bodies = <Object>[
        '{not json',
        '[]',
        {'reply': '', 'source': 'grok'},
        {'reply': 5, 'source': 'grok'},
        {'reply': 'hi', 'source': 'gpt'},
        {'reply': 'hi'},
        {'reply': 'hi', 'source': 'grok', 'safety': 'maybe'},
        {'reply': 'hi', 'source': 'grok', 'extra': true},
        {'reply': 'x' * 2001, 'source': 'grok'},
        {
          'reply': 'hi',
          'source': 'grok',
          'questions': ['a', 'b', 'c', 'd'],
        },
        {
          'reply': 'hi',
          'source': 'grok',
          'questions': [1],
        },
      ];
      for (final body in bodies) {
        await expectLater(
          _repository((_, _) async => _json(body)).send(_request()),
          throwsA(isA<CoachInvalidException>()),
          reason: '$body',
        );
      }
    });

    test('sceneQuestions without questions is invalid', () async {
      await expectLater(
        _repository((_, _) async => _json({'reply': 'Try.', 'source': 'grok'}))
            .send(_request(mode: CoachMode.sceneQuestions)),
        throwsA(isA<CoachInvalidException>()),
      );
    });

    test('a non-JSON content type is invalid', () async {
      final repository = _repository(
        (_, _) async => http.StreamedResponse(
          Stream.value(utf8.encode('{"reply":"hi","source":"grok"}')),
          200,
          headers: {'content-type': 'text/html'},
        ),
      );
      await expectLater(
        repository.send(_request()),
        throwsA(isA<CoachInvalidException>()),
      );
    });

    test('oversize responses are rejected, declared or streamed', () async {
      final big = 'x' * (CoachLimits.maxResponseBytes + 10);
      await expectLater(
        _repository((_, _) async => _json({'reply': big, 'source': 'grok'}))
            .send(_request()),
        throwsA(isA<CoachInvalidException>()),
      );
      await expectLater(
        _repository(
          (_, _) async => http.StreamedResponse(
            Stream.fromIterable([
              utf8.encode('{"reply":"'),
              List.filled(CoachLimits.maxResponseBytes, 120),
            ]),
            200,
            headers: {'content-type': 'application/json'},
          ),
        ).send(_request()),
        throwsA(isA<CoachInvalidException>()),
      );
    });

    test('oversize requests never leave the device', () async {
      var called = false;
      final repository = _repository((_, _) async {
        called = true;
        return _json({'reply': 'hi', 'source': 'grok'});
      });
      final huge = _request(
        messages: [
          for (var i = 0; i < 20; i++)
            CoachTurn(CoachRole.user, 'ğ' * CoachLimits.maxMessageChars),
        ],
      );
      await expectLater(
        repository.send(huge),
        throwsA(isA<CoachInvalidException>()),
      );
      expect(called, isFalse);
    });
  });

  group('resolveCoachEndpoint', () {
    final web = Uri.parse('https://soz.example.com/app/');
    Uri? resolve(Object? configured, {bool isWeb = false}) =>
        resolveCoachEndpoint(
          isWeb: isWeb,
          webBase: web,
          configured: configured,
        );

    test('web is always same-origin', () {
      expect(
        resolve('https://evil.example', isWeb: true),
        Uri.parse('https://soz.example.com/api/coach'),
      );
    });

    test('mobile needs an https base', () {
      expect(resolve(''), isNull);
      expect(resolve('   '), isNull);
      expect(resolve(null), isNull);
      expect(resolve(42), isNull);
      expect(resolve('http://soz.example.com'), isNull);
      expect(resolve('https://user:pw@soz.example.com'), isNull);
      expect(resolve('https://soz.example.com?x=1'), isNull);
      expect(resolve('ftp://soz.example.com'), isNull);
    });

    test('mobile appends the API path once', () {
      final expected = Uri.parse('https://soz.example.com/api/coach');
      expect(resolve('https://soz.example.com'), expected);
      expect(resolve('https://soz.example.com/'), expected);
      expect(resolve('https://soz.example.com/api/coach'), expected);
      expect(
        resolve('https://soz.example.com/base'),
        Uri.parse('https://soz.example.com/base/api/coach'),
      );
    });
  });

  group('consent storage', () {
    test('tryParse accepts only the current, well-formed document', () {
      final good = CoachConsent(
        granted: true,
        decidedAt: DateTime.utc(2026, 12, 1),
      );
      final parsed = CoachConsent.tryParse(jsonEncode(good.toJson()));
      expect(parsed?.granted, isTrue);
      expect(parsed?.decidedAt, DateTime.utc(2026, 12, 1));
      expect(parsed?.version, CoachConsent.currentVersion);

      expect(CoachConsent.tryParse(null), isNull);
      expect(CoachConsent.tryParse(''), isNull);
      expect(CoachConsent.tryParse('{oops'), isNull);
      expect(CoachConsent.tryParse('[]'), isNull);
      expect(
        CoachConsent.tryParse(jsonEncode({...good.toJson(), 'version': 0})),
        isNull,
      );
      expect(
        CoachConsent.tryParse(jsonEncode({...good.toJson(), 'granted': 'yes'})),
        isNull,
      );
      expect(
        CoachConsent.tryParse(
          jsonEncode({...good.toJson(), 'decidedAt': 'yesterday'}),
        ),
        isNull,
      );
    });

    test('the repository round-trips and tolerates clear()', () async {
      final database = LocalDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = LocalCoachConsentRepository(database);

      expect(await repository.load(), isNull);
      await repository.save(
        CoachConsent(granted: true, decidedAt: DateTime.utc(2026, 12, 2)),
      );
      expect((await repository.load())?.granted, isTrue);
      expect(
        await database.read(LocalCoachConsentRepository.storageKey),
        isNotNull,
      );

      await database.clear();
      expect(await repository.load(), isNull);

      await database.write(LocalCoachConsentRepository.storageKey, 'garbage');
      expect(await repository.load(), isNull);
    });
  });

  group('detectCoachCrisis', () {
    test('catches clear statements in both languages', () {
      for (final text in [
        'Kendimi öldürmek istiyorum',
        'intihar etmeyi düşünüyorum',
        'Yaşamak istemiyorum artık',
        'I want to kill myself',
        'I am thinking about suicide',
        'sometimes I wish I were dead',
        'I want to end my life',
      ]) {
        expect(detectCoachCrisis(text), isTrue, reason: text);
      }
    });

    test('ignores everyday idioms', () {
      for (final text in [
        'Öldürücü bir sunum yaptım',
        'This deadline is killing me',
        'I killed it at the interview',
        'Bir kahve alabilir miyim?',
        'I would like a table for two',
        '',
      ]) {
        expect(detectCoachCrisis(text), isFalse, reason: text);
      }
    });
  });
}
