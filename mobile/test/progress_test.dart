import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/features/progress/data/local_progress_repository.dart';
import 'package:soz_pratik/features/progress/progress.dart';

PracticeEntry entry(
  int day, {
  String exerciseId = 'l01-what-is-stuttering',
  int minutes = 3,
  int xp = 10,
  int? selfRating,
}) => PracticeEntry(
  kind: PracticeKind.exercise,
  activityId: exerciseId,
  levelId: 'l01',
  minutes: minutes,
  xp: xp,
  selfRating: selfRating,
  completedAt: DateTime(2026, 12, day, 9),
);

void main() {
  test('weekly totals are bounded by local calendar Mondays', () {
    final progress = PracticeProgress(
      entries: [entry(6), entry(7), entry(13), entry(14)],
    );
    expect(progress.weeklyMinutes(DateTime(2026, 12, 12)), 6);
  });

  test('streak counts each day once and continues from yesterday', () {
    final progress = PracticeProgress(
      entries: [entry(8), entry(9), entry(10), entry(10), entry(12)],
    );
    expect(progress.streakDays(DateTime(2026, 12, 11)), 3);
    expect(progress.streakDays(DateTime(2026, 12, 12)), 1);
    expect(progress.streakDays(DateTime(2026, 12, 14)), 0);
  });

  test('exercise counts, XP, daily minutes and self-ratings', () {
    final progress = PracticeProgress(
      entries: [
        entry(12, exerciseId: 'b', selfRating: 3),
        entry(11, exerciseId: 'a', xp: 15),
        entry(10, exerciseId: 'a', selfRating: 5),
        PracticeEntry(
          kind: PracticeKind.coach,
          activityId: 'cafe',
          minutes: 4,
          xp: 25,
          completedAt: DateTime(2026, 12, 12, 18),
        ),
      ],
    );
    expect(progress.exerciseCounts, {'a': 2, 'b': 1});
    expect(progress.totalXp, 60);
    expect(progress.totalMinutes, 13);
    expect(progress.dailyMinutes(DateTime(2026, 12, 12), days: 3), [3, 3, 7]);
    expect([for (final r in progress.selfRatings) r.rating], [5, 3]);
  });

  test('persisted target and simultaneous entries are retained', () async {
    final database = LocalDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = LocalProgressRepository(database);
    expect((await repository.load()).entries, isEmpty);
    await Future.wait([
      repository.add(entry(9)),
      repository.add(entry(10, selfRating: 4)),
      repository.add(entry(10, exerciseId: 'l01-first-rating', minutes: 2)),
      repository.setWeeklyTarget(50),
    ]);

    final loaded = await LocalProgressRepository(database).load();
    expect(loaded.weeklyTarget, 50);
    expect(loaded.entries, hasLength(3));
    expect(loaded.exerciseCounts, {
      'l01-what-is-stuttering': 2,
      'l01-first-rating': 1,
    });
    expect(loaded.selfRatings.single.rating, 4);
    expect(loaded.weeklyMinutes(DateTime(2026, 12, 10)), 8);
  });

  test('version 1 history loads as legacy minutes', () async {
    final database = LocalDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await database.write(
      'progress',
      jsonEncode({
        'weeklyTarget': 30,
        'entries': [
          {
            'lessonId': 'nefesle-basla',
            'title': 'Nefesle başla',
            'minutes': 5,
            'completedAt': '2026-12-10T09:00:00.000Z',
          },
        ],
      }),
    );

    final loaded = await LocalProgressRepository(database).load();
    expect(loaded.weeklyTarget, 30);
    final legacy = loaded.entries.single;
    expect(legacy.kind, PracticeKind.legacy);
    expect(legacy.legacyTitle, 'Nefesle başla');
    expect(loaded.exerciseCounts, isEmpty);
    expect(loaded.totalMinutes, 5);
  });

  test('unknown weekly targets fall back to the default', () async {
    final database = LocalDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await database.write(
      'progress',
      jsonEncode({'version': 2, 'weeklyTarget': 999, 'entries': []}),
    );
    final loaded = await LocalProgressRepository(database).load();
    expect(loaded.weeklyTarget, PracticeProgress.defaultTarget);
    expect(
      () => LocalProgressRepository(database).setWeeklyTarget(7),
      throwsArgumentError,
    );
  });

  test('clearing the database removes every feature document', () async {
    final database = LocalDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await LocalProgressRepository(database).add(entry(9));
    await database.write('practice.thoughts', '[]');
    await database.clear();
    expect(await database.read('progress'), isNull);
    expect(await database.read('practice.thoughts'), isNull);
    expect((await LocalProgressRepository(database).load()).entries, isEmpty);
  });
}
