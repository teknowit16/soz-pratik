import 'dart:convert';

/// Decodes a versioned practice-journal document. Returns `null` for a
/// missing document, invalid JSON, a non-object root or a version this build
/// does not understand, so callers fall back to an empty journal instead of
/// crashing on corrupt or foreign data.
Map<String, Object?>? decodeJournalDocument(
  String? raw, {
  required int version,
}) {
  if (raw == null || raw.isEmpty) return null;
  final Object? decoded;
  try {
    decoded = jsonDecode(raw);
  } on FormatException {
    return null;
  }
  if (decoded is! Map<String, Object?>) return null;
  if (decoded['version'] != version) return null;
  return decoded;
}

/// Typed, null-on-mismatch readers for one JSON object.
extension type const JournalObject(Map<String, Object?> json) {
  static JournalObject? from(Object? value) =>
      value is Map<String, Object?> ? JournalObject(value) : null;

  String? text(String key, {int maxLength = 2000, bool allowEmpty = false}) {
    final value = json[key];
    if (value is! String || value.length > maxLength) return null;
    if (!allowEmpty && value.trim().isEmpty) return null;
    return value;
  }

  int? integer(String key, {required int min, required int max}) {
    final value = json[key];
    if (value is! int || value < min || value > max) return null;
    return value;
  }

  bool? flag(String key) {
    final value = json[key];
    return value is bool ? value : null;
  }

  DateTime? date(String key) {
    final value = json[key];
    return value is String ? DateTime.tryParse(value) : null;
  }

  List<Object?>? list(String key) {
    final value = json[key];
    return value is List<Object?> ? value : null;
  }
}
