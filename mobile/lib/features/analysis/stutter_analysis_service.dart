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
  Future<AnalysisReport> analyze(TakeInfo? audio);
}

final class ExampleStutterAnalysisService implements StutterAnalysisService {
  const ExampleStutterAnalysisService();

  @override
  Future<AnalysisReport> analyze(TakeInfo? audio) async =>
      const AnalysisReport.example();
}

/// Why an analysis request produced no report. The UI maps each reason to a
/// localised message.
enum AnalysisFailureReason {
  /// No consent, no endpoint or no recording: nothing was sent.
  notSent,

  /// The recording could not be read back from storage.
  unreadable,

  /// Consent was withdrawn while the request was being prepared.
  consentChanged,

  /// The service did not answer in time.
  timeout,

  /// The service answered but its reply failed validation.
  badResponse,

  /// The service could not be reached.
  unreachable,

  /// The service refused or failed the request.
  rejected,
}

final class AnalysisFailure implements Exception {
  const AnalysisFailure(this.reason);

  final AnalysisFailureReason reason;

  @override
  String toString() => 'AnalysisFailure(${reason.name})';
}

final class ProxyStutterAnalysisService implements StutterAnalysisService {
  const ProxyStutterAnalysisService({
    required this.config,
    required this.takes,
    required this.clientFactory,
    required this.hasConsent,
    this.timeout = const Duration(seconds: 10),
  });

  final AnalysisConfig config;
  final TakeStore takes;
  final http.Client Function() clientFactory;

  /// True only when the current request has explicit user consent, the user
  /// is eligible, and that consent has not since been withdrawn.
  final bool Function() hasConsent;
  final Duration timeout;

  @override
  Future<AnalysisReport> analyze(TakeInfo? audio) async {
    final endpoint = config.analyzeEndpoint;
    if (endpoint == null || audio == null || !hasConsent()) {
      throw const AnalysisFailure(AnalysisFailureReason.notSent);
    }

    final Uint8List bytes;
    try {
      bytes = await takes.read(audio.takeId);
      if (parseWav(bytes).duration != audio.duration) {
        throw const FormatException('Recording changed');
      }
    } catch (_) {
      throw const AnalysisFailure(AnalysisFailureReason.unreadable);
    }
    if (!hasConsent()) {
      throw const AnalysisFailure(AnalysisFailureReason.consentChanged);
    }

    final client = clientFactory();
    final abort = Completer<void>();
    try {
      return await _request(client, endpoint, bytes, abort.future).timeout(
        timeout,
        onTimeout: () {
          abort.complete();
          throw const AnalysisFailure(AnalysisFailureReason.timeout);
        },
      );
    } on AnalysisFailure {
      rethrow;
    } on FormatException {
      throw const AnalysisFailure(AnalysisFailureReason.badResponse);
    } catch (_) {
      throw const AnalysisFailure(AnalysisFailureReason.unreachable);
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
      throw const AnalysisFailure(AnalysisFailureReason.rejected);
    }
    const maxResponseBytes = 16 * 1024;
    if (response.contentLength case final length?
        when length > maxResponseBytes) {
      throw const FormatException('Analysis response too large');
    }
    final body = BytesBuilder(copy: false);
    await for (final chunk in response.stream) {
      if (chunk.length > maxResponseBytes - body.length) {
        throw const FormatException('Analysis response too large');
      }
      body.add(chunk);
    }
    final decoded = jsonDecode(utf8.decode(body.takeBytes()));
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Invalid analysis response');
    }
    return AnalysisReport.fromProxy(decoded);
  }
}
