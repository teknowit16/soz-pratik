import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:soz_pratik/features/audio/audio.dart';

import 'analysis_report.dart';

final analysisConfigProvider = FutureProvider<AnalysisConfig>((ref) async {
  try {
    return AnalysisConfig.fromAsset(
      await rootBundle.loadString('assets/config.json'),
    );
  } on FlutterError {
    return const AnalysisConfig.disabled();
  }
});

final analysisHttpClientFactoryProvider = Provider<http.Client Function()>(
  (ref) => http.Client.new,
);

final class AnalysisConfig {
  const AnalysisConfig.disabled() : analyzeEndpoint = null;
  const AnalysisConfig._(this.analyzeEndpoint);

  final Uri? analyzeEndpoint;

  /// `analysisBaseUrl` is an HTTPS backend base URL with no secrets or query.
  /// The app sends WAV bytes to its `/analyze` route, without redirects.
  factory AnalysisConfig.fromAsset(String asset) {
    try {
      final decoded = jsonDecode(asset);
      if (decoded is Map<String, Object?>) {
        final value = decoded['analysisBaseUrl'];
        if (value is String && value.trim().isNotEmpty) {
          final uri = Uri.tryParse(value.trim());
          if (uri != null &&
              uri.scheme == 'https' &&
              uri.hasAuthority &&
              uri.host.isNotEmpty &&
              !uri.authority.contains('@') &&
              !uri.hasQuery &&
              !uri.hasFragment) {
            return AnalysisConfig._(
              uri.replace(
                pathSegments: [
                  ...uri.pathSegments.where((segment) => segment.isNotEmpty),
                  'analyze',
                ],
              ),
            );
          }
        }
      }
    } on FormatException {
      // Bad or absent configuration is not permission to transmit audio.
    }
    return const AnalysisConfig.disabled();
  }
}

abstract interface class StutterAnalysisService {
  Future<AnalysisReport> analyze(RecordedAudio? audio);
}

final class ExampleStutterAnalysisService implements StutterAnalysisService {
  const ExampleStutterAnalysisService();

  @override
  Future<AnalysisReport> analyze(RecordedAudio? audio) async =>
      const AnalysisReport.example();
}

final class AnalysisFailure implements Exception {
  const AnalysisFailure(this.message);

  final String message;
}

final class ProxyStutterAnalysisService implements StutterAnalysisService {
  const ProxyStutterAnalysisService({
    required this.config,
    required this.audioStore,
    required this.clientFactory,
    required this.hasConsent,
    this.timeout = const Duration(seconds: 10),
  });

  final AnalysisConfig config;
  final AudioStore audioStore;
  final http.Client Function() clientFactory;

  /// True only when the current request has explicit user consent, the user
  /// is eligible, and that consent has not since been withdrawn.
  final bool Function() hasConsent;
  final Duration timeout;

  @override
  Future<AnalysisReport> analyze(RecordedAudio? audio) async {
    final endpoint = config.analyzeEndpoint;
    if (endpoint == null || audio == null || !hasConsent()) {
      throw const AnalysisFailure(
        'Ses gönderilmedi. Gerçek analiz için geçerli izin ve bir kayıt gerekli.',
      );
    }

    final Uint8List bytes;
    try {
      bytes = await audioStore.readForAnalysis(audio);
    } catch (_) {
      throw const AnalysisFailure(
        'Ses kaydı okunamadı. Yeni bir kayıt alıp tekrar dene.',
      );
    }
    if (!hasConsent()) {
      throw const AnalysisFailure('İzin değiştiği için ses gönderilmedi.');
    }

    final client = clientFactory();
    final abort = Completer<void>();
    try {
      return await _request(client, endpoint, bytes, abort.future).timeout(
        timeout,
        onTimeout: () {
          abort.complete();
          throw const AnalysisFailure(
            'Analiz zamanında yanıt vermedi. Kaydın cihazında; tekrar deneyebilirsin.',
          );
        },
      );
    } on AnalysisFailure {
      rethrow;
    } on FormatException {
      throw const AnalysisFailure(
        'Analiz yanıtı doğrulanamadı. Tekrar deneyebilirsin.',
      );
    } catch (_) {
      throw const AnalysisFailure(
        'Analiz hizmetine ulaşılamadı. Bağlantını kontrol edip tekrar dene.',
      );
    } finally {
      if (!abort.isCompleted) abort.complete();
      client.close();
    }
  }

  Future<AnalysisReport> _request(
    http.Client client,
    Uri endpoint,
    Uint8List audio,
    Future<void> abort,
  ) async {
    final request = http.AbortableRequest('POST', endpoint, abortTrigger: abort)
      ..followRedirects = false
      ..headers['Content-Type'] = 'audio/wav'
      ..headers['Accept'] = 'application/json'
      ..bodyBytes = audio;
    final response = await client.send(request);
    if (response.statusCode != 200) {
      throw const AnalysisFailure(
        'Analiz hizmeti bu kaydı işleyemedi. Tekrar deneyebilirsin.',
      );
    }
    const maxResponseBytes = 16 * 1024;
    if (response.contentLength case final length?
        when length > maxResponseBytes) {
      throw const FormatException('Analiz yanıtı çok büyük.');
    }
    final body = BytesBuilder(copy: false);
    await for (final chunk in response.stream) {
      if (chunk.length > maxResponseBytes - body.length) {
        throw const FormatException('Analiz yanıtı çok büyük.');
      }
      body.add(chunk);
    }
    final decoded = jsonDecode(utf8.decode(body.takeBytes()));
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Analiz yanıtı geçersiz.');
    }
    return AnalysisReport.fromProxy(decoded);
  }
}
