import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:soz_pratik/core/data/local_database.dart';

/// The user's recorded decision about sending messages to the AI coach.
@immutable
final class CoachConsent {
  const CoachConsent({
    required this.granted,
    required this.decidedAt,
    this.version = currentVersion,
  });

  /// Bump when the consent text changes materially; older decisions then
  /// count as undecided and the user is asked again.
  static const currentVersion = 1;

  final bool granted;
  final DateTime decidedAt;
  final int version;

  Map<String, Object?> toJson() => {
    'version': version,
    'granted': granted,
    'decidedAt': decidedAt.toUtc().toIso8601String(),
  };

  static CoachConsent? tryParse(String? raw) {
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, Object?>) return null;
      final version = json['version'];
      final granted = json['granted'];
      final decidedAt = json['decidedAt'];
      if (version != currentVersion ||
          granted is! bool ||
          decidedAt is! String) {
        return null;
      }
      final time = DateTime.tryParse(decidedAt);
      return time == null
          ? null
          : CoachConsent(granted: granted, decidedAt: time);
    } on FormatException {
      return null;
    }
  }
}

abstract interface class CoachConsentRepository {
  /// The stored decision, or null when none is stored (never asked, cleared,
  /// unreadable or recorded for an older consent text).
  Future<CoachConsent?> load();

  Future<void> save(CoachConsent consent);
}

class LocalCoachConsentRepository implements CoachConsentRepository {
  const LocalCoachConsentRepository(this._database);

  static const storageKey = 'coach.aiConsent.v1';

  final LocalDatabase _database;

  @override
  Future<CoachConsent?> load() async =>
      CoachConsent.tryParse(await _database.read(storageKey));

  @override
  Future<void> save(CoachConsent consent) =>
      _database.write(storageKey, jsonEncode(consent.toJson()));
}
