import 'dart:convert';

import 'package:soz_pratik/core/data/local_database.dart';

import '../domain/practice_progress.dart';

/// Stores practice history as one JSON document.
///
/// Version 1 documents (before the journey) carried `lessonId` and `title`;
/// they load as [PracticeKind.legacy] entries so minutes and streaks survive.
class LocalProgressRepository implements ProgressRepository {
  const LocalProgressRepository(this.database);

  static const _key = 'progress';
  static const _version = 2;
  final LocalDatabase database;

  @override
  Future<PracticeProgress> load() async {
    final stored = await database.read(_key);
    if (stored == null) return PracticeProgress();
    final json = jsonDecode(stored) as Map<String, dynamic>;
    final version = json['version'] as int? ?? 1;
    final entries = [
      for (final value in json['entries'] as List<dynamic>)
        version >= 2
            ? _entry(value as Map<String, dynamic>)
            : _legacyEntry(value as Map<String, dynamic>),
    ];
    final target = json['weeklyTarget'];
    return PracticeProgress(
      entries: entries,
      weeklyTarget: target is int && PracticeProgress.targets.contains(target)
          ? target
          : PracticeProgress.defaultTarget,
    );
  }

  static PracticeEntry _entry(Map<String, dynamic> item) => PracticeEntry(
    kind: PracticeKind.values.asNameMap()[item['kind']] ?? PracticeKind.legacy,
    activityId: item['activityId'] as String,
    levelId: item['levelId'] as String?,
    minutes: item['minutes'] as int,
    xp: item['xp'] as int? ?? 0,
    selfRating: item['selfRating'] as int?,
    completedAt: DateTime.parse(item['completedAt'] as String),
    legacyTitle: item['legacyTitle'] as String?,
  );

  static PracticeEntry _legacyEntry(Map<String, dynamic> item) => PracticeEntry(
    kind: PracticeKind.legacy,
    activityId: item['lessonId'] as String? ?? 'legacy',
    minutes: item['minutes'] as int,
    completedAt: DateTime.parse(item['completedAt'] as String),
    legacyTitle: item['title'] as String?,
  );

  static Map<String, Object?> _encode(PracticeEntry entry) => {
    'kind': entry.kind.name,
    'activityId': entry.activityId,
    if (entry.levelId != null) 'levelId': entry.levelId,
    'minutes': entry.minutes,
    'xp': entry.xp,
    if (entry.selfRating != null) 'selfRating': entry.selfRating,
    'completedAt': entry.completedAt.toUtc().toIso8601String(),
    if (entry.legacyTitle != null) 'legacyTitle': entry.legacyTitle,
  };

  Future<PracticeProgress> _update(
    PracticeProgress Function(PracticeProgress) change,
  ) => database.transaction(() async {
    final progress = change(await load());
    await database.write(
      _key,
      jsonEncode({
        'version': _version,
        'weeklyTarget': progress.weeklyTarget,
        'entries': [for (final entry in progress.entries) _encode(entry)],
      }),
    );
    return progress;
  });

  @override
  Future<PracticeProgress> add(PracticeEntry entry) => _update(
    (previous) => PracticeProgress(
      entries: [entry, ...previous.entries],
      weeklyTarget: previous.weeklyTarget,
    ),
  );

  @override
  Future<PracticeProgress> setWeeklyTarget(int minutes) {
    if (!PracticeProgress.targets.contains(minutes)) {
      throw ArgumentError.value(minutes, 'minutes');
    }
    return _update(
      (previous) =>
          PracticeProgress(entries: previous.entries, weeklyTarget: minutes),
    );
  }
}
