import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/coach_models.dart';
import '../domain/session_review.dart';
import 'coach_http_error.dart';
import 'coach_repository.dart';
import 'coach_session_client.dart';
import 'native_origin.dart';

/// Talks to the söz. server's `POST /api/coach` proxy. Strictly validates
/// both directions and maps every failure to a [CoachException].
class HttpCoachRepository implements CoachRepository {
  HttpCoachRepository({
    required this.endpoint,
    http.Client Function()? createClient,
    this.sessions,
    this.timeout = const Duration(seconds: 30),
  }) : _createClient = createClient ?? http.Client.new;

  final Uri endpoint;
  final Duration timeout;
  final http.Client Function() _createClient;

  /// Mints and attaches the anonymous session. Null only in tests that talk
  /// to a stand-in server.
  final CoachSessionClient? sessions;

  static const _defaultRetryAfter = Duration(seconds: 30);
  static const _maxRetryAfter = Duration(minutes: 5);
  static const _maxReplyChars = 2000;
  static const _maxQuestionChars = 300;

  @override
  Future<CoachReply> send(CoachRequest request) async {
    final body = utf8.encode(jsonEncode(request.toJson()));
    if (body.length > CoachLimits.maxRequestBytes) {
      throw const CoachInvalidException('request too large');
    }
    return _attempt(body, (client) async {
      return parseReply(await _readBody(client, body), request.mode);
    });
  }

  @override
  Future<SessionReview> review(CoachRequest request) async {
    final body = utf8.encode(jsonEncode(request.toJson()));
    if (body.length > CoachLimits.maxRequestBytes) {
      throw const CoachInvalidException('request too large');
    }
    return _attempt(body, (client) async {
      final review = SessionReview.tryParse(await _readBody(client, body));
      if (review == null) throw const CoachInvalidException('invalid review');
      return review;
    });
  }

  Future<T> _attempt<T>(
    List<int> body,
    Future<T> Function(http.Client client) parse,
  ) async {
    var refreshed = false;
    while (true) {
      final client = _createClient();
      try {
        return await parse(client).timeout(timeout);
      } on CoachSessionInvalidException {
        if (refreshed || sessions == null) rethrow;
        refreshed = true;
        await sessions!.invalidate();
      } on CoachException {
        rethrow;
      } on TimeoutException catch (error) {
        throw CoachNetworkException(error);
      } on FormatException catch (error) {
        throw CoachInvalidException(error.message);
      } on Exception catch (error) {
        throw CoachNetworkException(error);
      } finally {
        client.close();
      }
    }
  }

  Future<String> _readBody(http.Client client, List<int> body) async {
    final outgoing = http.Request('POST', endpoint)
      ..headers['Content-Type'] = 'application/json'
      ..headers['Accept'] = 'application/json'
      ..bodyBytes = body;
    stampNativeOrigin(outgoing.headers, endpoint);
    await sessions?.stamp(outgoing.headers);
    final response = await client.send(outgoing);

    if (response.statusCode == 429) {
      await response.stream.drain<void>();
      throw CoachRateLimitedException(
        _retryAfter(response.headers['retry-after']),
      );
    }
    if (response.statusCode != 200) {
      final failure = await coachExceptionForStatus(
        response.statusCode,
        response.stream,
        retryAfter: response.headers['retry-after'],
      );
      if (failure != null) throw failure;
      throw response.statusCode >= 500
          ? CoachNetworkException('HTTP ${response.statusCode}')
          : CoachInvalidException('HTTP ${response.statusCode}');
    }
    final type = response.headers['content-type']
        ?.split(';')
        .first
        .trim()
        .toLowerCase();
    if (type != 'application/json') {
      await response.stream.drain<void>();
      throw const CoachInvalidException('unexpected content type');
    }
    if ((response.contentLength ?? 0) > CoachLimits.maxResponseBytes) {
      await response.stream.drain<void>();
      throw const CoachInvalidException('response too large');
    }

    final bytes = <int>[];
    await for (final chunk in response.stream) {
      if (bytes.length + chunk.length > CoachLimits.maxResponseBytes) {
        throw const CoachInvalidException('response too large');
      }
      bytes.addAll(chunk);
    }
    return utf8.decode(bytes);
  }

  static Duration _retryAfter(String? header) {
    final seconds = int.tryParse(header?.trim() ?? '');
    if (seconds == null || seconds < 1) return _defaultRetryAfter;
    final value = Duration(seconds: seconds);
    return value > _maxRetryAfter ? _maxRetryAfter : value;
  }

  /// Validates a response body against the API contract.
  static CoachReply parseReply(String raw, CoachMode mode) {
    final Object? json;
    try {
      json = jsonDecode(raw);
    } on FormatException {
      throw const CoachInvalidException('response is not JSON');
    }
    if (json is! Map<String, Object?>) {
      throw const CoachInvalidException('response is not an object');
    }
    const known = {'reply', 'source', 'safety', 'questions'};
    if (json.keys.any((key) => !known.contains(key))) {
      throw const CoachInvalidException('unknown response field');
    }

    final reply = json['reply'];
    if (reply is! String ||
        reply.trim().isEmpty ||
        reply.runes.length > _maxReplyChars) {
      throw const CoachInvalidException('invalid reply');
    }
    final source = switch (json['source']) {
      'grok' => CoachSource.grok,
      'safety' => CoachSource.safety,
      _ => throw const CoachInvalidException('invalid source'),
    };
    final safety = switch (json['safety']) {
      null => null,
      'crisis' => CoachSafety.crisis,
      'offTopic' => CoachSafety.offTopic,
      _ => throw const CoachInvalidException('invalid safety'),
    };

    final rawQuestions = json['questions'];
    final questions = <String>[];
    if (rawQuestions != null) {
      if (rawQuestions is! List<Object?> || rawQuestions.length > 3) {
        throw const CoachInvalidException('invalid questions');
      }
      for (final question in rawQuestions) {
        if (question is! String ||
            question.trim().isEmpty ||
            question.runes.length > _maxQuestionChars) {
          throw const CoachInvalidException('invalid question');
        }
        questions.add(question.trim());
      }
    }
    if (mode == CoachMode.sceneQuestions &&
        safety == null &&
        questions.isEmpty) {
      throw const CoachInvalidException('questions missing');
    }
    return CoachReply(
      text: reply.trim(),
      source: source,
      safety: safety,
      questions: questions,
    );
  }
}
