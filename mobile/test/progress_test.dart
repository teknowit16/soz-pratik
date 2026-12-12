import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/features/progress/data/local_progress_repository.dart';
import 'package:soz_pratik/features/progress/progress.dart';

PracticeEntry entry(int day, {String? lessonId, int minutes = 3}) =>
    PracticeEntry(
      lessonId: lessonId,
      title: 'Nefesle başla',
      minutes: minutes,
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

  test(
    'persisted target and simultaneous practice entries are retained',
    () async {
      final database = LocalDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = LocalProgressRepository(database);
      expect((await repository.load()).entries, isEmpty);
      await Future.wait([
        repository.add(entry(9, lessonId: 'breath')),
        repository.add(entry(10, lessonId: 'breath')),
        repository.add(entry(10, minutes: 2)),
        repository.setWeeklyTarget(15),
      ]);

      final loaded = await LocalProgressRepository(database).load();
      expect(loaded.weeklyTarget, 15);
      expect(loaded.entries, hasLength(3));
      expect(loaded.completedLessonIds, {'breath'});
      expect(loaded.weeklyMinutes(DateTime(2026, 12, 10)), 8);
    },
  );
}
