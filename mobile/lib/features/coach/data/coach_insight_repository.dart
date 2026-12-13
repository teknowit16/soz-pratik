import 'dart:convert';

import 'package:soz_pratik/core/data/local_database.dart';

import '../domain/coach_insight.dart';
import '../domain/speaking_situation.dart';

/// Stores coach notes as one JSON document. Message text is never written.
abstract interface class CoachInsightRepository {
  Future<List<CoachInsight>> load();

  Future<List<CoachInsight>> save(List<CoachInsight> insights);
}

class LocalCoachInsightRepository implements CoachInsightRepository {
  const LocalCoachInsightRepository(this.database);

  static const key = 'coach-insights';
  static const _version = 1;
  static const maxNotes = 8;

  final LocalDatabase database;

  @override
  Future<List<CoachInsight>> load() async {
    final stored = await database.read(key);
    if (stored == null) return const [];
    final json = jsonDecode(stored);
    if (json is! Map<String, dynamic>) return const [];
    final raw = json['insights'];
    if (raw is! List<dynamic>) return const [];
    return [
      for (final item in raw)
        if (item is Map<String, dynamic>) ?_decode(item),
    ].take(maxNotes).toList();
  }

  @override
  Future<List<CoachInsight>> save(List<CoachInsight> insights) async {
    final kept = insights.take(maxNotes).toList();
    await database.write(
      key,
      jsonEncode({
        'version': _version,
        'insights': [for (final insight in kept) _encode(insight)],
      }),
    );
    return kept;
  }

  static CoachInsight? _decode(Map<String, dynamic> item) {
    final situation = SpeakingSituation.values.asNameMap()[item['situation']];
    final place = item['place'];
    final at = item['at'];
    if (situation == null || place is! String || at is! String) return null;
    final parsed = DateTime.tryParse(at);
    if (parsed == null) return null;
    final focus = item['focus'];
    return CoachInsight(
      situation: situation,
      place: place,
      focus: focus is String && focus.trim().isNotEmpty ? focus.trim() : null,
      at: parsed.toLocal(),
    );
  }

  static Map<String, Object?> _encode(CoachInsight insight) => {
    'situation': insight.situation.name,
    'place': insight.place,
    if (insight.focus != null) 'focus': insight.focus,
    'at': insight.at.toUtc().toIso8601String(),
  };
}
