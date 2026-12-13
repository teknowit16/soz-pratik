import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/features/audio/audio.dart';
import 'package:soz_pratik/features/coach/coach.dart';
import 'package:soz_pratik/l10n/generated/app_localizations.dart';

import 'support/coach_fakes.dart';
import 'support/voice_harness.dart';

const _locales = [Locale('tr'), Locale('en')];

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

HttpCoachVoiceRepository _repository(
  Future<http.Response> Function(http.Request request) handler, {
  CoachSessionClient? sessions,
}) => HttpCoachVoiceRepository(
  coachEndpoint: Uri.parse('https://soz.test/api/coach'),
  sessions: sessions,
  createClient: () => MockClient(handler),
);

void main() {
  group('HttpCoachVoiceRepository', () {
    test('speech retries once when the session is rejected', () async {
      final sessions = MemoryCoachSessionClient();
      final tokens = <String>[];
      var calls = 0;
      final repository = _repository((request) async {
        calls += 1;
        tokens.add(request.headers['x-soz-session'] ?? '');
        if (calls == 1) {
          return http.Response(
            '{"error":"session_invalid"}',
            401,
            headers: {'content-type': 'application/json'},
          );
        }
        return _json({'text': 'Merhaba'});
      }, sessions: sessions);
      expect(
        await repository.transcribe(
          silentWav(const Duration(seconds: 1)),
          locale: 'tr',
        ),
        'Merhaba',
      );
      expect(calls, 2);
      expect(tokens, ['test-session', 'test-session-1']);
    });

    test(
      'transcribe posts the WAV as multipart and returns the text',
      () async {
        late http.Request seen;
        final repository = _repository((request) async {
          seen = request;
          return _json({'text': ' Bir kahve lütfen. '});
        });
        final wav = silentWav(const Duration(seconds: 1));
        final text = await repository.transcribe(wav, locale: 'tr');
        expect(text, 'Bir kahve lütfen.');
        expect(seen.url.toString(), 'https://soz.test/api/coach/transcribe');
        expect(seen.headers['content-type'], startsWith('multipart/form-data'));
        final body = latin1.decode(seen.bodyBytes);
        expect(body, contains('name="locale"'));
        expect(body, contains('name="audio"'));
        expect(body, contains('filename="speech.wav"'));
      },
    );

    test('speak posts JSON and returns the audio bytes', () async {
      late http.Request seen;
      final repository = _repository((request) async {
        seen = request;
        return http.Response.bytes(
          [9, 8, 7],
          200,
          headers: {'content-type': 'audio/mpeg'},
        );
      });
      final audio = await repository.speak('Merhaba', locale: 'tr');
      expect(audio, Uint8List.fromList([9, 8, 7]));
      expect(seen.url.toString(), 'https://soz.test/api/coach/speak');
      expect(jsonDecode(seen.body), {'text': 'Merhaba', 'locale': 'tr'});
    });

    test('maps server answers to coach exceptions', () async {
      Future<Object?> failure(http.Response response) async {
        try {
          await _repository((_) async => response)
              .transcribe(silentWav(const Duration(seconds: 1)), locale: 'en');
        } on Object catch (error) {
          return error;
        }
        return null;
      }

      expect(
        await failure(_json({'error': 'ai_unavailable'}, 503)),
        isA<CoachUnavailableException>(),
      );
      expect(
        await failure(_json({'error': 'no_speech'}, 422)),
        isA<CoachNoSpeechException>(),
      );
      final limited = await failure(
        http.Response('{}', 429, headers: {'retry-after': '12'}),
      );
      expect(
        (limited! as CoachRateLimitedException).retryAfter,
        const Duration(seconds: 12),
      );
      expect(
        await failure(_json({'error': 'x'}, 500)),
        isA<CoachNetworkException>(),
      );
      expect(
        await failure(_json({'error': 'x'}, 400)),
        isA<CoachInvalidException>(),
      );
      expect(await failure(_json({'text': ''})), isA<CoachInvalidException>());
      expect(
        await failure(
          http.Response('<html>', 200, headers: {'content-type': 'text/html'}),
        ),
        isA<CoachInvalidException>(),
      );
    });

    test('a speak answer that is not audio is rejected', () async {
      final repository = _repository((_) async => _json({'text': 'no'}));
      expect(
        repository.speak('Hi', locale: 'en'),
        throwsA(isA<CoachInvalidException>()),
      );
    });

    test('a connection failure is a network exception', () async {
      final repository = _repository(
        (_) async => throw http.ClientException('offline'),
      );
      expect(
        repository.speak('Hi', locale: 'en'),
        throwsA(isA<CoachNetworkException>()),
      );
    });
  });

  for (final locale in _locales) {
    final l10n = lookupAppLocalizations(locale);
    final code = locale.languageCode;

    group('Voice chat (${locale.languageCode})', () {
      late FakeCoachVoiceRepository voice;
      late FakeVoiceRecorder recorder;
      late FakePlayerLog players;
      late FakeCoachRepository repository;
      late MemoryConsentRepository consent;

      setUp(() {
        voice = FakeCoachVoiceRepository();
        recorder = FakeVoiceRecorder();
        players = FakePlayerLog();
        repository = FakeCoachRepository();
        consent = MemoryConsentRepository(grantedConsent());
      });

      Future<void> open(WidgetTester tester) async {
        await pumpCoach(
          tester,
          const PracticeRoomScreen(),
          locale: locale,
          overrides: coachOverrides(
            repository: repository,
            consent: consent,
            voice: voice,
            recorder: recorder,
            player: players.player,
          ),
        );
        final card = find.byKey(const ValueKey('coach-scenario-cafe'));
        await tester.ensureVisible(card);
        await tester.pumpAndSettle();
        await tester.tap(card);
        await tester.pumpAndSettle();
      }

      Future<void> record(WidgetTester tester) async {
        await tester.tap(find.byTooltip(l10n.coachVoiceStart));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text(l10n.coachVoiceStop), findsOneWidget);
        await tester.pump(const Duration(seconds: 2));
        await tester.tap(find.text(l10n.coachVoiceStop));
        await tester.pumpAndSettle();
      }

      testWidgets('a voice message is transcribed, answered and read aloud', (
        tester,
      ) async {
        await open(tester);
        await record(tester);

        expect(voice.transcribed, hasLength(1));
        expect(voice.transcribed.single.locale, code);
        expect(recorder.starts, 1);
        expect(find.text('A tea, please.'), findsOneWidget);
        expect(repository.requests, hasLength(1));
        expect(repository.requests.single.messages.last.text, 'A tea, please.');
        expect(find.text('Reply 1'), findsOneWidget);

        expect(voice.spoken.single.text, 'Reply 1');
        expect(voice.spoken.single.locale, code);
        expect(players.player.plays, 1);
        expect(players.player.opened, isNotNull);
        expect(find.text(l10n.coachVoiceSpeaking), findsOneWidget);

        players.player.complete();
        await tester.pumpAndSettle();
        expect(find.text(l10n.coachVoiceSpeaking), findsNothing);
      });

      testWidgets('typed messages are not read aloud, but can be listened to', (
        tester,
      ) async {
        await open(tester);
        await tester.enterText(find.byType(TextField), 'Hello');
        await tester.pump();
        await tester.tap(find.byTooltip(l10n.coachSend));
        await tester.pumpAndSettle();
        expect(find.text('Reply 1'), findsOneWidget);
        expect(voice.spoken, isEmpty);

        await tester.tap(find.text(l10n.coachVoiceListen).last);
        await tester.pumpAndSettle();
        expect(voice.spoken.single.text, 'Reply 1');
        expect(players.player.plays, 1);
        expect(find.text(l10n.coachVoiceStopListening), findsWidgets);

        await tester.tap(find.text(l10n.coachVoiceStopListening).last);
        await tester.pumpAndSettle();
        expect(find.text(l10n.coachVoiceSpeaking), findsNothing);
      });

      testWidgets('turning replies-aloud off keeps replies silent', (
        tester,
      ) async {
        await open(tester);
        await tester.tap(find.text(l10n.coachVoiceRepliesAloud));
        await tester.pump();
        await record(tester);
        expect(find.text('Reply 1'), findsOneWidget);
        expect(voice.spoken, isEmpty);
      });

      testWidgets('speech that cannot be fetched is reported', (tester) async {
        voice.speakError = const CoachUnavailableException();
        await open(tester);
        await record(tester);
        expect(find.text('Reply 1'), findsOneWidget);
        expect(find.text(l10n.coachErrorUnavailable), findsOneWidget);
        expect(players.player.plays, 0);
      });

      testWidgets('a recording without speech explains itself', (tester) async {
        voice.transcribeError = const CoachNoSpeechException();
        await open(tester);
        await record(tester);
        expect(find.text(l10n.coachVoiceNoSpeech), findsOneWidget);
        expect(repository.requests, isEmpty);
        await tester.tap(find.byTooltip(l10n.commonClose));
        await tester.pump();
        expect(find.text(l10n.coachVoiceNoSpeech), findsNothing);
      });

      testWidgets('an unavailable transcription service is reported', (
        tester,
      ) async {
        voice.transcribeError = const CoachUnavailableException();
        await open(tester);
        await record(tester);
        expect(find.text(l10n.coachErrorUnavailable), findsOneWidget);
        expect(repository.requests, isEmpty);
      });

      testWidgets('a refused microphone shows how to continue', (tester) async {
        recorder.access = MicAccess.denied;
        await open(tester);
        await tester.tap(find.byTooltip(l10n.coachVoiceStart));
        await tester.pumpAndSettle();
        expect(find.text(l10n.coachVoiceMicDenied), findsOneWidget);
        expect(find.byType(TextField), findsOneWidget);
      });

      testWidgets('a blocked or missing microphone has its own message', (
        tester,
      ) async {
        recorder.access = MicAccess.blocked;
        await open(tester);
        await tester.tap(find.byTooltip(l10n.coachVoiceStart));
        await tester.pumpAndSettle();
        expect(find.text(l10n.coachVoiceMicBlocked), findsOneWidget);
      });

      testWidgets('cancelling a recording sends nothing', (tester) async {
        await open(tester);
        await tester.tap(find.byTooltip(l10n.coachVoiceStart));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.tap(find.text(l10n.commonCancel));
        await tester.pumpAndSettle();
        expect(recorder.cancels, 1);
        expect(voice.transcribed, isEmpty);
        expect(find.byType(TextField), findsOneWidget);
      });

      testWidgets('the microphone asks for AI consent first', (tester) async {
        consent.value = null;
        await open(tester);
        await tester.tap(find.byTooltip(l10n.coachVoiceStart));
        await tester.pumpAndSettle();
        expect(find.text(l10n.coachConsentTitle), findsOneWidget);
        expect(recorder.starts, 0);

        await tester.tap(find.text(l10n.coachConsentAllow));
        await tester.pumpAndSettle();
        expect(recorder.starts, 1);
        expect(find.text(l10n.coachVoiceStop), findsOneWidget);
      });

      testWidgets('declining consent never opens the microphone', (
        tester,
      ) async {
        consent.value = null;
        await open(tester);
        await tester.tap(find.byTooltip(l10n.coachVoiceStart));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.coachConsentDecline));
        await tester.pumpAndSettle();
        expect(recorder.starts, 0);
        expect(recorder.accessRequests, 0);
      });

      testWidgets('a crisis in a voice message gets the 112 card locally', (
        tester,
      ) async {
        voice.transcript = code == 'tr'
            ? 'Kendimi öldürmek istiyorum'
            : 'I want to kill myself';
        await open(tester);
        await record(tester);
        expect(find.text(l10n.coachCrisisCardTitle), findsOneWidget);
        expect(repository.requests, isEmpty);
        expect(voice.spoken, isEmpty);
      });
    });
  }
}

/// Hands the same fake player to the controller for the whole test.
class FakePlayerLog {
  final player = FakeTakePlayer();
}
