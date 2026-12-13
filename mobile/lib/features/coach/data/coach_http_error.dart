import 'dart:convert';

import '../domain/coach_models.dart';

/// Reads a small JSON error body and maps the paid-route codes.
///
/// Returns null when the status is not one of these coach failures, so the
/// caller keeps its own handling for rate limits and success. [retryAfter]
/// is the `Retry-After` header, used when the coach is busy.
Future<CoachException?> coachExceptionForStatus(
  int status,
  Stream<List<int>> body, {
  String? retryAfter,
}) async {
  final code = await _errorCode(body);
  if (code == 'coach_busy') return CoachBusyException(_retryAfter(retryAfter));
  if (status == 401 || code == 'session_invalid') {
    return const CoachSessionInvalidException();
  }
  if (status == 503 || code == 'ai_unavailable') {
    return const CoachUnavailableException();
  }
  return null;
}

Duration _retryAfter(String? header) {
  final seconds = int.tryParse(header?.trim() ?? '');
  if (seconds == null || seconds < 1) return const Duration(seconds: 30);
  final value = Duration(seconds: seconds);
  const max = Duration(minutes: 5);
  return value > max ? max : value;
}

Future<String?> _errorCode(Stream<List<int>> body) async {
  final bytes = <int>[];
  await for (final chunk in body) {
    bytes.addAll(chunk);
    if (bytes.length > 240) break;
  }
  try {
    final decoded = jsonDecode(utf8.decode(bytes));
    final error = decoded is Map<String, dynamic> ? decoded['error'] : null;
    return error is String ? error : null;
  } on FormatException {
    return null;
  }
}
