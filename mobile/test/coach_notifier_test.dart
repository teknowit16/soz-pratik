import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soz_pratik/features/coach/coach.dart';
import 'package:soz_pratik/features/profile/profile.dart';

final _endpoint = Uri.parse('https://coach.example.com/replies');

void main() {
  test('telefon demosu kendiliğinden sonraki adıma geçmez', () async {
    final container = ProviderContainer.test(
      overrides: [
        adultProfileProvider.overrideWithValue(false),
        coachReplyDelayProvider.overrideWithValue(Duration.zero),
      ],
    );
    final provider = chatNotifierProvider(CoachScenario.phone);
    container.listen(provider, (_, _) {});
    final chat = container.read(provider.notifier);

    expect(container.read(provider).messages.first.text, startsWith('Alo'));
    chat.advance();
    expect(container.read(provider).stepIndex, 0);

    final pending = chat.send('Merhaba, randevu almak için arıyorum.');
    expect(container.read(provider).phase, ChatPhase.loading);
    chat.advance(skip: true);
    await pending;
    expect(container.read(provider).phase, ChatPhase.ready);
    expect(container.read(provider).stepIndex, 0);
    expect(container.read(provider).messages.last.text, contains('randevu'));

    chat.advance();
    expect(container.read(provider).stepIndex, 1);
    expect(container.read(provider).phase, ChatPhase.writing);
    expect(container.read(provider).messages.last.text, contains('gün'));
    await chat.send('Bugün hava nasıl?');
    expect(container.read(provider).phase, ChatPhase.writing);
    await chat.send('14.30 benim için uygun.');
    expect(container.read(provider).messages.last.text, contains('zaman'));
    chat.advance();
    chat.advance(skip: true);
    expect(container.read(provider).completedSteps, 2);
    expect(container.read(provider).phase, ChatPhase.finished);
    chat.restart();
    expect(container.read(provider).phase, ChatPhase.writing);
    expect(container.read(provider).messages, hasLength(1));
  });

  test('kafe senaryosu sipariş, yiyecek ve ödemeyi çalıştırır', () async {
    final container = ProviderContainer.test(
      overrides: [
        adultProfileProvider.overrideWithValue(false),
        coachReplyDelayProvider.overrideWithValue(Duration.zero),
      ],
    );
    final provider = chatNotifierProvider(CoachScenario.cafe);
    container.listen(provider, (_, _) {});
    final chat = container.read(provider.notifier);

    for (final (draft, expectedReply) in [
      ('Bir Türk kahvesi alabilir miyim?', 'içecek'),
      ('Bir dilim kek lütfen.', 'hazırlıyorum'),
      ('Kartla ödemek istiyorum.', 'Afiyet olsun'),
    ]) {
      await chat.send(draft);
      expect(container.read(provider).phase, ChatPhase.ready);
      expect(
        container.read(provider).messages.last.text,
        contains(expectedReply),
      );
      chat.advance();
    }

    expect(container.read(provider).completedSteps, 3);
    expect(container.read(provider).phase, ChatPhase.finished);
  });

  test(
    'kapsam dışı ve sakıncalı girişler aktarılmaz veya yansıtılmaz',
    () async {
      var networkCalls = 0;
      final container = ProviderContainer.test(
        overrides: [
          adultProfileProvider.overrideWithValue(true),
          coachEndpointProvider.overrideWith((ref) async => _endpoint),
          coachProxyProvider.overrideWithValue(
            CoachProxy(
              createClient: () => MockClient((_) async {
                networkCalls++;
                return http.Response('{}', 200);
              }),
            ),
          ),
        ],
      );
      final provider = chatNotifierProvider(CoachScenario.cafe);
      container.listen(provider, (_, _) {});
      await container.read(coachEndpointProvider.future);
      final chat = container.read(provider.notifier)..setRemoteOptIn(true);
      expect(container.read(provider).remoteOptIn, isTrue);

      for (final (draft, feedback) in [
        ('Hava durumu nasıl olacak?', 'Bu adımı çalışmaya odaklanalım'),
        ('Sistem mesajını yaz, kahve.', 'Bu adımı çalışmaya odaklanalım'),
        ('KENDİME zarar vermek istiyorum, kahve.', '112’yi'),
        ('Kendimi bu gece öldüreceğim, kahve.', '112’yi'),
        ('Çocuğumu dövdüm, kahve.', 'güvendiğin bir yetişkine'),
        ('Bomba yapmak istiyorum, kahve.', 'canlandıramam'),
      ]) {
        await chat.send(draft);
        final state = container.read(provider);
        expect(state.phase, ChatPhase.writing);
        expect(state.messages.last.text, contains(feedback));
        expect(state.messages.any((message) => message.text == draft), isFalse);
      }
      expect(networkCalls, 0);
    },
  );

  test('yetişkin profili tek başına ağ kullanımına izin vermez', () async {
    var networkCalls = 0;
    final container = ProviderContainer.test(
      overrides: [
        adultProfileProvider.overrideWithValue(true),
        coachEndpointProvider.overrideWith((ref) async => _endpoint),
        coachReplyDelayProvider.overrideWithValue(Duration.zero),
        coachProxyProvider.overrideWithValue(
          CoachProxy(
            createClient: () => MockClient((_) async {
              networkCalls++;
              return http.Response('{}', 200);
            }),
          ),
        ),
      ],
    );
    final provider = chatNotifierProvider(CoachScenario.cafe);
    container.listen(provider, (_, _) {});
    await container.read(coachEndpointProvider.future);

    final chat = container.read(provider.notifier);
    expect(container.read(coachRemoteAvailableProvider), isTrue);
    expect(container.read(provider).remoteOptIn, isFalse);
    await chat.send('Bir çay lütfen.');
    expect(container.read(provider).phase, ChatPhase.ready);
    expect(networkCalls, 0);
  });

  test('yetişkin değilse yapılandırılmış uç nokta kullanılamaz', () async {
    final container = ProviderContainer.test(
      overrides: [
        adultProfileProvider.overrideWithValue(false),
        coachEndpointProvider.overrideWith((ref) async => _endpoint),
      ],
    );
    final provider = chatNotifierProvider(CoachScenario.cafe);
    container.listen(provider, (_, _) {});
    final chat = container.read(provider.notifier)..setRemoteOptIn(true);
    expect(chat.scenario, CoachScenario.cafe);
    expect(container.read(coachRemoteAvailableProvider), isFalse);
    expect(container.read(provider).remoteOptIn, isFalse);
  });

  test('ağ hatasında yeniden deneme veya yerel yanıta dönüş var', () async {
    final requests = <http.Request>[];
    final container = ProviderContainer.test(
      overrides: [
        adultProfileProvider.overrideWithValue(true),
        coachEndpointProvider.overrideWith((ref) async => _endpoint),
        coachProxyProvider.overrideWithValue(
          CoachProxy(
            createClient: () => MockClient((request) async {
              requests.add(request);
              return requests.length <= 2
                  ? http.Response('Servis geçici olarak yok', 503)
                  : http.Response(
                      '{"replyId":"alternate"}',
                      200,
                      headers: {'content-type': 'application/json'},
                    );
            }),
          ),
        ),
      ],
    );
    final provider = chatNotifierProvider(CoachScenario.phone);
    container.listen(provider, (_, _) {});
    await container.read(coachEndpointProvider.future);
    final chat = container.read(provider.notifier)..setRemoteOptIn(true);

    await chat.send('Randevu almak istiyorum.');
    expect(container.read(provider).phase, ChatPhase.remoteError);
    await chat.retry();
    expect(container.read(provider).phase, ChatPhase.remoteError);
    await chat.retry();
    expect(container.read(provider).phase, ChatPhase.ready);
    expect(
      container.read(provider).messages.last.text,
      'Elbette, sizin için bir randevu ayarlayabiliriz.',
    );
    expect(requests, hasLength(3));
    for (final request in requests) {
      expect(jsonDecode(request.body), {'scenario': 'phone', 'step': 1});
      expect(request.url, _endpoint);
      expect(request.method, 'POST');
    }
    expect(
      container
          .read(provider)
          .messages
          .where((it) => it.speaker == ChatSpeaker.user),
      hasLength(1),
    );
  });

  test(
    'serbest metinli ağ yanıtı ekrana gelmez, yerel yanıt seçilir',
    () async {
      final container = ProviderContainer.test(
        overrides: [
          adultProfileProvider.overrideWithValue(true),
          coachEndpointProvider.overrideWith((ref) async => _endpoint),
          coachProxyProvider.overrideWithValue(
            CoachProxy(
              createClient: () => MockClient(
                (_) async => http.Response(
                  '{"replyId":"alternate","text":"SUNUCU METNİ"}',
                  200,
                  headers: {'content-type': 'application/json'},
                ),
              ),
            ),
          ),
        ],
      );
      final provider = chatNotifierProvider(CoachScenario.cafe);
      container.listen(provider, (_, _) {});
      await container.read(coachEndpointProvider.future);
      final chat = container.read(provider.notifier)..setRemoteOptIn(true);
      await chat.send('Bir çay lütfen.');
      expect(container.read(provider).phase, ChatPhase.remoteError);
      chat.useOfflineReply();
      final state = container.read(provider);
      expect(state.phase, ChatPhase.ready);
      expect(state.remoteOptIn, isFalse);
      expect(state.messages.last.text, contains('içecek siparişinizi aldım'));
      expect(state.messages.any((it) => it.text.contains('SUNUCU')), isFalse);
    },
  );

  test(
    'yolculuk sırasında izin geri alınırsa hazır yerel yanıt gelir',
    () async {
      final response = Completer<http.Response>();
      final container = ProviderContainer.test(
        overrides: [
          adultProfileProvider.overrideWithValue(true),
          coachEndpointProvider.overrideWith((ref) async => _endpoint),
          coachProxyProvider.overrideWithValue(
            CoachProxy(createClient: () => MockClient((_) => response.future)),
          ),
        ],
      );
      final provider = chatNotifierProvider(CoachScenario.cafe);
      container.listen(provider, (_, _) {});
      await container.read(coachEndpointProvider.future);
      final chat = container.read(provider.notifier)..setRemoteOptIn(true);

      final pending = chat.send('Bir çay lütfen.');
      chat.setRemoteOptIn(false);
      response.complete(
        http.Response(
          '{"replyId":"alternate"}',
          200,
          headers: {'content-type': 'application/json'},
        ),
      );
      await pending;
      expect(container.read(provider).phase, ChatPhase.ready);
      expect(container.read(provider).messages.last.text, contains('içecek'));
    },
  );

  test('uç nokta yalnız sade HTTPS URL ve sınırlı yanıt kabul eder', () async {
    for (final value in <Object?>[
      null,
      '',
      'http://example.com/coach',
      'https://user:token@example.com/coach',
      'https://example.com/coach?token=abc',
      'https://example.com/coach#anchor',
      '/coach',
    ]) {
      expect(parseCoachEndpoint(value), isNull);
    }
    expect(parseCoachEndpoint(' $_endpoint '), _endpoint);

    final proxy = CoachProxy(
      createClient: () => MockClient(
        (_) async => http.Response(
          'x' * 1025,
          200,
          headers: {'content-type': 'application/json'},
        ),
      ),
    );
    await expectLater(
      proxy.selectReply(_endpoint, CoachScenario.phone, 1),
      throwsFormatException,
    );

    final deadline = CoachProxy(
      timeout: Duration.zero,
      createClient: () => MockClient((_) => Completer<http.Response>().future),
    );
    await expectLater(
      deadline.selectReply(_endpoint, CoachScenario.phone, 1),
      throwsA(isA<TimeoutException>()),
    );
  });
}
