import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import 'support/journey_fixture.dart';

void main() {
  final catalog = fixtureCatalog(
    levels: [
      [ExerciseKind.learn, ExerciseKind.selfRating],
      [ExerciseKind.breathing, ExerciseKind.guided],
      [ExerciseKind.reading, ExerciseKind.pacing],
    ],
  );
  final l1 = catalog.levels[0];
  final l2 = catalog.levels[1];
  final l3 = catalog.levels[2];

  test('only the first level is open on a fresh journey', () {
    final progress = JourneyProgress.compute(catalog, const {});
    expect(progress.of(l1).status, LevelStatus.available);
    expect(progress.of(l2).status, LevelStatus.locked);
    expect(progress.of(l3).status, LevelStatus.locked);
    expect(progress.currentLevel, l1);
    expect(progress.isGalaxyUnlocked(catalog.galaxies.single), isTrue);
  });

  test('a partially done level is in progress and keeps the next locked', () {
    final progress = JourneyProgress.compute(catalog, {'lv1-e0': 1});
    expect(progress.of(l1).status, LevelStatus.inProgress);
    expect(progress.of(l1).completedExercises, 1);
    expect(progress.of(l1).ratio, 0.5);
    expect(progress.of(l1).stars, 0);
    expect(progress.of(l2).status, LevelStatus.locked);
  });

  test('completing a level unlocks the next and earns repeat stars', () {
    final progress = JourneyProgress.compute(catalog, {
      'lv1-e0': 4,
      'lv1-e1': 2,
      'lv2-e0': 1,
    });
    expect(progress.of(l1).status, LevelStatus.completed);
    expect(progress.of(l1).stars, 2);
    expect(progress.of(l2).status, LevelStatus.inProgress);
    expect(progress.of(l3).status, LevelStatus.locked);
    expect(progress.currentLevel, l2);
    expect(progress.completedLevels, 1);
    expect(progress.totalStars, 2);
    expect(progress.galaxyRatio(catalog.galaxies.single), closeTo(1 / 3, 1e-9));
  });

  test('stars cap at three and a finished journey has no current level', () {
    final counts = {for (final exercise in catalog.exercises) exercise.id: 9};
    final progress = JourneyProgress.compute(catalog, counts);
    expect(progress.currentLevel, isNull);
    expect(progress.totalStars, 9);
    expect(progress.galaxyRatio(catalog.galaxies.single), 1);
  });

  test('progress in a locked level does not count until it opens', () {
    final progress = JourneyProgress.compute(catalog, {'lv3-e0': 1});
    expect(progress.of(l3).status, LevelStatus.locked);
    expect(progress.of(l3).completedExercises, 0);
  });
}
