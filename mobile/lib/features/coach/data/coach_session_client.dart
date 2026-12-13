import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/coach_models.dart';
import 'native_origin.dart';

/// Puts `X-Soz-Session` on a paid request and can drop a rejected token.
abstract interface class CoachSessionClient {
  Future<void> stamp(Map<String, String> headers);

  /// Forgets the cached token so the next [stamp] mints a new one.
  Future<void> invalidate();
}

/// A stand-in that never talks to the network. [invalidate] changes the token
/// so a retry is visible in tests.
class MemoryCoachSessionClient implements CoachSessionClient {
  MemoryCoachSessionClient({this.token = 'test-session'});

  String token;
  int stamps = 0;
  int invalidations = 0;

  @override
  Future<void> stamp(Map<String, String> headers) async {
    stamps += 1;
    headers['X-Soz-Session'] = token;
  }

  @override
  Future<void> invalidate() async {
    invalidations += 1;
    token = 'test-session-$invalidations';
  }
}

/// Mints `POST /api/session` and caches the token until a minute before it
/// expires. A 401 `session_invalid` calls [invalidate] and the next request
/// mints again.
class HttpCoachSessionClient implements CoachSessionClient {
  HttpCoachSessionClient({
    required this.endpoint,
    http.Client Function()? createClient,
    DateTime Function()? clock,
    this.timeout = const Duration(seconds: 15),
  }) : _createClient = createClient ?? http.Client.new,
       _clock = clock ?? DateTime.now;

  final Uri endpoint;
  final Duration timeout;
  final http.Client Function() _createClient;
  final DateTime Function() _clock;

  String? _token;
  DateTime? _refreshAt;

  static const _refreshEarly = Duration(minutes: 1);

  @override
  Future<void> invalidate() async {
    _token = null;
    _refreshAt = null;
  }

  @override
  Future<void> stamp(Map<String, String> headers) async {
    headers['X-Soz-Session'] = await _current();
  }

  Future<String> _current() async {
    final now = _clock().toUtc();
    final cached = _token;
    final refreshAt = _refreshAt;
    if (cached != null && refreshAt != null && now.isBefore(refreshAt)) {
      return cached;
    }
    final minted = await _mint();
    _token = minted.token;
    _refreshAt = minted.expiresAt.toUtc().subtract(_refreshEarly);
    return minted.token;
  }

  Future<({String token, DateTime expiresAt})> _mint() async {
    final client = _createClient();
    try {
      final request = http.Request('POST', endpoint)
        ..headers['Accept'] = 'application/json';
      stampNativeOrigin(request.headers, endpoint);
      final response = await client.send(request).timeout(timeout);
      final bytes = await response.stream.toBytes();
      if (response.statusCode != 200) {
        throw const CoachUnavailableException();
      }
      return _parse(utf8.decode(bytes));
    } on CoachException {
      rethrow;
    } on TimeoutException {
      throw const CoachNetworkException('session timed out');
    } on Exception catch (error) {
      throw CoachNetworkException(error);
    } finally {
      client.close();
    }
  }

  static ({String token, DateTime expiresAt}) _parse(String raw) {
    final Object? json;
    try {
      json = jsonDecode(raw);
    } on FormatException {
      throw const CoachInvalidException('session is not JSON');
    }
    if (json is! Map<String, Object?>) {
      throw const CoachInvalidException('session is not an object');
    }
    final token = json['token'];
    final expiresAt = json['expiresAt'];
    if (token is! String || token.isEmpty || token.length > 512) {
      throw const CoachInvalidException('invalid session token');
    }
    if (expiresAt is! String) {
      throw const CoachInvalidException('invalid session expiry');
    }
    final expiry = DateTime.tryParse(expiresAt);
    if (expiry == null) {
      throw const CoachInvalidException('invalid session expiry');
    }
    return (token: token, expiresAt: expiry.toUtc());
  }
}
