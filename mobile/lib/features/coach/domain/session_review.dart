import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'learner_profile.dart';

/// One structured note from a finished practice conversation.
@immutable
final class SessionReview {
  const SessionReview({
    required this.createdAt,
    required this.summary,
    required this.strengths,
    required this.techniquesNoticed,
    required this.nextSteps,
    required this.suggestedLevels,
  });

  final DateTime createdAt;
  final String summary;
  final List<String> strengths;
  final List<String> techniquesNoticed;
  final List<String> nextSteps;
  final List<int> suggestedLevels;

  /// Reads a server review. [createdAt] is when this device stored it.
  static SessionReview? tryParse(String raw, {DateTime? createdAt}) {
    final Object? json;
    try {
      json = jsonDecode(raw);
    } on FormatException {
      return null;
    }
    if (json is! Map) return null;
    return decode(json, createdAt: createdAt);
  }

  /// Reads one stored or server object. A server object has no [createdAt].
  static SessionReview? decode(
    Map<dynamic, dynamic> json, {
    DateTime? createdAt,
  }) {
    return _fromMap(json, createdAt ?? DateTime.now().toUtc());
  }

  Map<String, Object?> toJson() => {
    'createdAt': createdAt.toUtc().toIso8601String(),
    'summary': summary,
    'strengths': strengths,
    'techniquesNoticed': techniquesNoticed,
    'nextSteps': nextSteps,
    'suggestedLevels': suggestedLevels,
  };

  static SessionReview? _fromMap(
    Map<dynamic, dynamic> json,
    DateTime createdAt,
  ) {
    final summary = json['summary'];
    if (summary is! String ||
        summary.trim().isEmpty ||
        summary.runes.length > 400) {
      return null;
    }
    final strengths = _lines(json['strengths'], 3);
    final nextSteps = _lines(json['nextSteps'], 3);
    final techniques = _ids(json['techniquesNoticed']);
    final levels = _levels(json['suggestedLevels']);
    if (strengths == null ||
        nextSteps == null ||
        techniques == null ||
        levels == null) {
      return null;
    }
    final storedAt = json['createdAt'];
    final when = storedAt is String
        ? DateTime.tryParse(storedAt)?.toUtc()
        : null;
    return SessionReview(
      createdAt: when ?? createdAt.toUtc(),
      summary: summary.trim(),
      strengths: strengths,
      techniquesNoticed: techniques,
      nextSteps: nextSteps,
      suggestedLevels: levels,
    );
  }
}

List<String>? _lines(Object? value, int max) {
  if (value is! List || value.length > max) return null;
  final lines = <String>[];
  for (final item in value) {
    if (item is! String || item.trim().isEmpty || item.runes.length > 160) {
      return null;
    }
    lines.add(item.trim());
  }
  return List.unmodifiable(lines);
}

List<String>? _ids(Object? value) {
  if (value is! List || value.length > 4) return null;
  final ids = <String>[];
  for (final item in value) {
    if (item is! String || !profileTechniques.contains(item)) return null;
    ids.add(item);
  }
  return List.unmodifiable(ids);
}

List<int>? _levels(Object? value) {
  if (value is! List || value.length > 3) return null;
  final levels = <int>[];
  for (final item in value) {
    if (item is! int || item < 1 || item > 40) return null;
    levels.add(item);
  }
  return List.unmodifiable(levels);
}
