import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../coach/data/native_origin.dart';
import '../application/intake_ai.dart';
import '../domain/intake_narrative.dart';
import 'soz_session.dart';

/// Follow-ups and the narrative on `POST /api/intake/*`, with `X-Soz-Session`.
class HttpIntakeClient implements IntakeAiClient, IntakeTranscriber {
  HttpIntakeClient({
    required Uri coachEndpoint,
    SozSession? session,
    http.Client Function()? createClient,
    this.timeout = const Duration(seconds: 30),
  }) : _session =
           session ??
           SozSession(endpoint: coachEndpoint, createClient: createClient),
       _followups = sozApiUri(coachEndpoint, 'intake/followups'),
       _analyze = sozApiUri(coachEndpoint, 'intake/analyze'),
       _transcribe = sozApiUri(coachEndpoint, 'coach/transcribe'),
       _createClient = createClient ?? http.Client.new;

  final SozSession _session;
  final Uri _followups;
  final Uri _analyze;
  final Uri _transcribe;
  final Duration timeout;
  final http.Client Function() _createClient;

  @override
  Future<List<String>> followups({
    required String locale,
    required Map<String, Object?> payload,
  }) async {
    final json = await _post(_followups, {'locale': locale, ...payload});
    if (json['crisis'] == true) return const [];
    final questions = json['questions'];
    if (questions is! List || questions.length != 3) {
      throw const IntakeAiException(IntakeAiFailure.invalid);
    }
    final lines = <String>[];
    for (final item in questions) {
      if (item is! String || !item.contains('?') || item.length < 12) {
        throw const IntakeAiException(IntakeAiFailure.invalid);
      }
      lines.add(item);
    }
    return lines;
  }

  @override
  Future<IntakeNarrative> analyze({
    required String locale,
    required Map<String, Object?> payload,
  }) async {
    final json = await _post(_analyze, {'locale': locale, ...payload});
    if (json['crisis'] == true) {
      throw const IntakeAiException(IntakeAiFailure.unavailable);
    }
    final narrative = IntakeNarrative.tryParse(json);
    if (narrative == null) {
      throw const IntakeAiException(IntakeAiFailure.invalid);
    }
    return narrative;
  }

  @override
  Future<String> transcribe({
    required Uint8List wav,
    required String locale,
  }) async {
    final token = await _session.token();
    final request = http.MultipartRequest('POST', _transcribe)
      ..headers['Accept'] = 'application/json'
      ..headers['X-Soz-Session'] = token
      ..fields['locale'] = locale
      ..files.add(
        http.MultipartFile.fromBytes('audio', wav, filename: 'speech.wav'),
      );
    stampNativeOrigin(request.headers, _transcribe);
    final json = await _send(request);
    final text = json['text'];
    if (text is! String || text.trim().isEmpty) {
      throw const IntakeAiException(IntakeAiFailure.invalid);
    }
    return text.trim();
  }

  Future<Map<String, Object?>> _post(Uri uri, Map<String, Object?> body) async {
    final token = await _session.token();
    final request = http.Request('POST', uri)
      ..headers['Accept'] = 'application/json'
      ..headers['Content-Type'] = 'application/json'
      ..headers['X-Soz-Session'] = token
      ..bodyBytes = utf8.encode(jsonEncode(body));
    stampNativeOrigin(request.headers, uri);
    return _send(request);
  }

  Future<Map<String, Object?>> _send(http.BaseRequest request) async {
    final client = _createClient();
    try {
      final response = await client.send(request).timeout(timeout);
      final bytes = await _read(response, 64 * 1024);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(utf8.decode(bytes));
        if (decoded is! Map) {
          throw const IntakeAiException(IntakeAiFailure.invalid);
        }
        return decoded.map((key, value) => MapEntry('$key', value));
      }
      throw IntakeAiException(_failure(response.statusCode, _error(bytes)));
    } on IntakeAiException {
      rethrow;
    } on FormatException {
      throw const IntakeAiException(IntakeAiFailure.invalid);
    } on Exception {
      throw const IntakeAiException(IntakeAiFailure.unavailable);
    } finally {
      client.close();
    }
  }
}

Future<List<int>> _read(http.StreamedResponse response, int maxBytes) async {
  final bytes = <int>[];
  await for (final chunk in response.stream) {
    if (bytes.length + chunk.length > maxBytes) {
      throw const IntakeAiException(IntakeAiFailure.invalid);
    }
    bytes.addAll(chunk);
  }
  return bytes;
}

String? _error(List<int> bytes) {
  try {
    final decoded = jsonDecode(utf8.decode(bytes));
    final error = decoded is Map ? decoded['error'] : null;
    return error is String ? error : null;
  } on FormatException {
    return null;
  }
}

IntakeAiFailure _failure(int status, String? code) {
  if (status == 401 || code == 'session_invalid') {
    return IntakeAiFailure.sessionInvalid;
  }
  if (status == 429 || code == 'rate_limited') {
    return IntakeAiFailure.rateLimited;
  }
  if (code == 'coach_busy') return IntakeAiFailure.busy;
  if (status == 415 ||
      status == 413 ||
      status == 400 ||
      code == 'invalid_request') {
    return IntakeAiFailure.invalid;
  }
  if (status == 503 || code == 'ai_unavailable') {
    return IntakeAiFailure.unavailable;
  }
  return status >= 500 ? IntakeAiFailure.unavailable : IntakeAiFailure.invalid;
}
