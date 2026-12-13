import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../application/intake_ai.dart';
import '../../coach/data/native_origin.dart';

/// Mints `POST /api/session` and caches the token until shortly before it
/// expires. One instance per coach endpoint.
final sozSessionProvider = Provider.family<SozSession, Uri>(
  (ref, endpoint) => SozSession(endpoint: endpoint),
);

class SozSession {
  SozSession({
    required Uri endpoint,
    http.Client Function()? createClient,
    this.timeout = const Duration(seconds: 15),
  }) : sessionUri = sozApiUri(endpoint, 'session'),
       _createClient = createClient ?? http.Client.new;

  final Uri sessionUri;
  final Duration timeout;
  final http.Client Function() _createClient;

  String? _token;
  DateTime? _expiresAt;

  void clear() {
    _token = null;
    _expiresAt = null;
  }

  /// A live token, minting one when the cache is empty or about to expire.
  Future<String> token() async {
    final cached = _token;
    final expiry = _expiresAt;
    if (cached != null &&
        expiry != null &&
        DateTime.now().toUtc().isBefore(
          expiry.subtract(const Duration(seconds: 30)),
        )) {
      return cached;
    }
    final minted = await _mint();
    _token = minted.$1;
    _expiresAt = minted.$2;
    return minted.$1;
  }

  Future<(String, DateTime)> _mint() async {
    final client = _createClient();
    try {
      final request = http.Request('POST', sessionUri)
        ..headers['Accept'] = 'application/json'
        ..headers['Content-Type'] = 'application/json'
        ..bodyBytes = utf8.encode('{}');
      stampNativeOrigin(request.headers, sessionUri);
      final response = await client.send(request).timeout(timeout);
      final bytes = await _read(response, 4 * 1024);
      if (response.statusCode != 200) {
        throw IntakeAiException(_failure(response.statusCode, _error(bytes)));
      }
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map) {
        throw const IntakeAiException(IntakeAiFailure.invalid);
      }
      final token = decoded['token'];
      final expiresAt = DateTime.tryParse('${decoded['expiresAt']}')?.toUtc();
      if (token is! String || token.isEmpty || expiresAt == null) {
        throw const IntakeAiException(IntakeAiFailure.invalid);
      }
      return (token, expiresAt);
    } finally {
      client.close();
    }
  }
}

/// `https://host/api/coach` → `https://host/api/<name>`.
Uri sozApiUri(Uri coachEndpoint, String name) {
  final path = coachEndpoint.path.endsWith('/')
      ? coachEndpoint.path.substring(0, coachEndpoint.path.length - 1)
      : coachEndpoint.path;
  const coachPath = '/api/coach';
  final root = path.endsWith(coachPath)
      ? path.substring(0, path.length - coachPath.length)
      : path;
  return coachEndpoint.replace(path: '$root/api/$name');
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
