import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:soz_pratik/features/analysis/analysis.dart';
import 'package:soz_pratik/features/audio/audio.dart';

import 'audio_wav_fixture.dart';

class _Client extends http.BaseClient {
  _Client(this.respond);

  final Future<http.StreamedResponse> Function(http.BaseRequest) respond;
  bool closed = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      respond(request);

  @override
  void close() => closed = true;
}

void main() {
  final config = AnalysisConfig.fromAsset(
    '{"analysisBaseUrl":"https://example.test/practice/"}',
  );
  const valid =
      '{"score":72,"confidence":0.45,"ratings":{"fluency":71,"pace":74,"pauses":69}}';
  late MemoryTakeStore store;
  late TakeInfo audio;

  setUp(() async {
    store = MemoryTakeStore();
    audio = await store.save('take-1', fakeWav());
  });

  test('example result is fixed and has no confidence', () async {
    const example = ExampleStutterAnalysisService();
    final withAudio = await example.analyze(audio);
    final withoutAudio = await example.analyze(null);
    expect(withAudio.toJson(), withoutAudio.toJson());
    expect(withAudio.isExample, isTrue);
    expect(withAudio.confidence, isNull);
  });

  test('rejects unsafe or absent HTTPS configuration', () {
    for (final url in [
      '',
      'http://example.test',
      'https:///api',
      'https://key@example.test',
      'https://example.test/?token=key',
      'https://example.test/#secret',
    ]) {
      expect(
        AnalysisConfig.fromAsset(jsonEncode({'analysisBaseUrl': url}))
            .analyzeEndpoint,
        isNull,
      );
    }
  });

  test('no client creation without both opt-in and configuration', () async {
    for (final (base, consent) in [
      (config, false),
      (const AnalysisConfig.disabled(), true),
    ]) {
      final service = ProxyStutterAnalysisService(
        config: base,
        takes: store,
        clientFactory: () => fail('Client must not be constructed'),
        hasConsent: () => consent,
      );
      await expectLater(
        service.analyze(audio),
        throwsA(
          isA<AnalysisFailure>().having(
            (failure) => failure.reason,
            'reason',
            AnalysisFailureReason.notSent,
          ),
        ),
      );
    }
  });

  test('sends only WAV to HTTPS proxy; validates low confidence', () async {
    final client = _Client((request) async {
      expect(request.url, Uri.parse('https://example.test/practice/analyze'));
      expect(request.method, 'POST');
      expect(request.followRedirects, isFalse);
      expect(request.headers['Content-Type'], 'audio/wav');
      expect(request.headers['Authorization'], isNull);
      expect(await request.finalize().toBytes(), fakeWav());
      return http.StreamedResponse(Stream.value(utf8.encode(valid)), 200);
    });
    final service = ProxyStutterAnalysisService(
      config: config,
      takes: store,
      clientFactory: () => client,
      hasConsent: () => true,
    );
    final result = await service.analyze(audio);
    expect(result.hasLowConfidence, isTrue);
    expect(result.isExample, isFalse);
    expect(client.closed, isTrue);
  });

  test('does not send a take that changed since it was measured', () async {
    final service = ProxyStutterAnalysisService(
      config: config,
      takes: store,
      clientFactory: () => fail('Client must not be constructed'),
      hasConsent: () => true,
    );
    await store.save('take-1', fakeWav(seconds: 2));
    await expectLater(
      service.analyze(audio),
      throwsA(
        isA<AnalysisFailure>().having(
          (failure) => failure.reason,
          'reason',
          AnalysisFailureReason.unreadable,
        ),
      ),
    );
    await store.delete('take-1');
    await expectLater(service.analyze(audio), throwsA(isA<AnalysisFailure>()));
  });

  test('stops when consent is withdrawn before sending', () async {
    var consent = true;
    final service = ProxyStutterAnalysisService(
      config: config,
      takes: store,
      clientFactory: () => fail('Client must not be constructed'),
      hasConsent: () => consent,
    );
    consent = false;
    await expectLater(
      service.analyze(audio),
      throwsA(
        isA<AnalysisFailure>().having(
          (failure) => failure.reason,
          'reason',
          AnalysisFailureReason.notSent,
        ),
      ),
    );
  });

  test('maps HTTP failures to reasons', () async {
    Future<AnalysisFailureReason> reasonFor(
      Future<http.StreamedResponse> Function(http.BaseRequest) respond,
    ) async {
      final service = ProxyStutterAnalysisService(
        config: config,
        takes: store,
        clientFactory: () => _Client(respond),
        hasConsent: () => true,
      );
      try {
        await service.analyze(audio);
      } on AnalysisFailure catch (failure) {
        return failure.reason;
      }
      fail('expected a failure');
    }

    expect(
      await reasonFor((_) async => http.StreamedResponse(Stream.empty(), 500)),
      AnalysisFailureReason.rejected,
    );
    expect(
      await reasonFor((_) async => throw const SocketException('offline')),
      AnalysisFailureReason.unreachable,
    );
    expect(
      await reasonFor(
        (_) async => http.StreamedResponse(Stream.value(utf8.encode('{')), 200),
      ),
      AnalysisFailureReason.badResponse,
    );
  });

  test('rejects invalid scores and limits chunked response size', () async {
    for (final body in [
      utf8.encode(valid.replaceFirst('"score":72', '"score":101')),
      List.filled(17000, 32),
    ]) {
      final client = _Client((_) async {
        return http.StreamedResponse(Stream.value(body), 200);
      });
      final service = ProxyStutterAnalysisService(
        config: config,
        takes: store,
        clientFactory: () => client,
        hasConsent: () => true,
      );
      await expectLater(
        service.analyze(audio),
        throwsA(isA<AnalysisFailure>()),
      );
      expect(client.closed, isTrue);
    }
  });

  test(
    'deadline includes a stalled response body and aborts the request',
    () async {
      final stream = StreamController<List<int>>();
      final aborted = Completer<void>();
      final client = _Client((request) async {
        unawaited(
          (request as http.AbortableRequest).abortTrigger!.then((_) {
            aborted.complete();
            unawaited(stream.close());
          }),
        );
        return http.StreamedResponse(stream.stream, 200);
      });
      final service = ProxyStutterAnalysisService(
        config: config,
        takes: store,
        clientFactory: () => client,
        hasConsent: () => true,
        timeout: const Duration(milliseconds: 80),
      );
      await expectLater(
        service.analyze(audio),
        throwsA(
          isA<AnalysisFailure>().having(
            (failure) => failure.reason,
            'reason',
            AnalysisFailureReason.timeout,
          ),
        ),
      );
      await aborted.future.timeout(const Duration(seconds: 1));
      expect(client.closed, isTrue);
    },
  );
}
