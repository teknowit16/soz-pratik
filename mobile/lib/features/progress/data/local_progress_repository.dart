import 'dart:convert';

import 'package:soz_pratik/core/data/local_database.dart';

import '../domain/practice_progress.dart';

class LocalProgressRepository implements ProgressRepository {
  const LocalProgressRepository(this.database);

  static const _key = 'progress';
  final LocalDatabase database;

  @override
  Future<PracticeProgress> load() async {
    final stored = await database.read(_key);
    if (stored == null) return const PracticeProgress();
    final json = jsonDecode(stored) as Map<String, dynamic>;
    final entries = (json['entries'] as List<dynamic>).map((value) {
      final item = value as Map<String, dynamic>;
      return PracticeEntry(
        lessonId: item['lessonId'] as String?,
        title: item['title'] as String,
        minutes: item['minutes'] as int,
        completedAt: DateTime.parse(item['completedAt'] as String),
      );
    });
    final target = json['weeklyTarget'];
    return PracticeProgress(
      entries: List.unmodifiable(entries),
      weeklyTarget: target is int && PracticeProgress.targets.contains(target)
          ? target
          : 20,
    );
  }

  Future<PracticeProgress> _update(
    PracticeProgress Function(PracticeProgress) change,
  ) => database.transaction(() async {
    final progress = change(await load());
    await database.write(
      _key,
      jsonEncode({
        'weeklyTarget': progress.weeklyTarget,
        'entries': [
          for (final entry in progress.entries)
            {
              'lessonId': entry.lessonId,
              'title': entry.title,
              'minutes': entry.minutes,
              'completedAt': entry.completedAt.toUtc().toIso8601String(),
            },
        ],
      }),
    );
    return progress;
  });

  @override
  Future<PracticeProgress> add(PracticeEntry entry) => _update(
    (previous) => PracticeProgress(
      entries: List.unmodifiable([entry, ...previous.entries]),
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
