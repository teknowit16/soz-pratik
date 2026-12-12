import 'dart:async';
import 'dart:convert';
import 'dart:io';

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
  late Directory directory;
  late AudioStore store;
  late RecordedAudio audio;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('soz_analysis_test_');
    store = AudioStore(() async => directory);
    final name = store.newFileName();
    final file = File(await store.createPath(name));
    await file.writeAsBytes(fakeWav());
    audio = await store.inspect(name);
  });
  tearDown(() async => directory.delete(recursive: true));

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
        audioStore: store,
        clientFactory: () => fail('Client must not be constructed'),
        hasConsent: () => consent,
      );
      await expectLater(
        service.analyze(audio),
        throwsA(isA<AnalysisFailure>()),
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
      audioStore: store,
      clientFactory: () => client,
      hasConsent: () => true,
    );
    final result = await service.analyze(audio);
    expect(result.hasLowConfidence, isTrue);
    expect(result.isExample, isFalse);
    expect(client.closed, isTrue);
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
        audioStore: store,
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
        audioStore: store,
        clientFactory: () => client,
        hasConsent: () => true,
        timeout: const Duration(milliseconds: 80),
      );
      await expectLater(
        service.analyze(audio),
        throwsA(
          isA<AnalysisFailure>().having(
            (failure) => failure.message,
            'message',
            contains('zamanında'),
          ),
        ),
      );
      await aborted.future.timeout(const Duration(seconds: 1));
      expect(client.closed, isTrue);
    },
  );
}
