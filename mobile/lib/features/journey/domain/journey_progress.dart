import 'package:flutter/foundation.dart';

import 'journey_models.dart';

enum LevelStatus { locked, available, inProgress, completed }

@immutable
final class LevelProgress {
  const LevelProgress({
    required this.level,
    required this.status,
    required this.completedExercises,
    required this.stars,
  });

  final JourneyLevel level;
  final LevelStatus status;

  /// Distinct exercises of this level completed at least once.
  final int completedExercises;

  /// 0–3: the number of full passes through the level, capped at three.
  /// Repetition is how fluency skills consolidate, so replays earn stars.
  final int stars;

  int get totalExercises => level.exercises.length;
  double get ratio =>
      totalExercises == 0 ? 0 : completedExercises / totalExercises;
  bool get isPlayable => status != LevelStatus.locked;
}

/// Journey state derived from how often each exercise has been completed.
///
/// Levels unlock strictly in order: a level opens once every exercise of the
/// previous level has been completed at least once.
final class JourneyProgress {
  factory JourneyProgress.compute(
    JourneyCatalog catalog,
    Map<String, int> exerciseCounts,
  ) {
    final levels = <String, LevelProgress>{};
    var previousCompleted = true;
    for (final level in catalog.levels) {
      final counts = [
        for (final exercise in level.exercises)
          exerciseCounts[exercise.id] ?? 0,
      ];
      final completed = counts.where((count) => count > 0).length;
      final passes = counts.isEmpty
          ? 0
          : counts.reduce((a, b) => a < b ? a : b);
      final isComplete = counts.isNotEmpty && completed == counts.length;
      final status = !previousCompleted
          ? LevelStatus.locked
          : isComplete
          ? LevelStatus.completed
          : completed > 0
          ? LevelStatus.inProgress
          : LevelStatus.available;
      levels[level.id] = LevelProgress(
        level: level,
        status: status,
        completedExercises: status == LevelStatus.locked ? 0 : completed,
        stars: status == LevelStatus.completed ? passes.clamp(1, 3) : 0,
      );
      previousCompleted = status == LevelStatus.completed;
    }
    return JourneyProgress._(catalog, levels);
  }

  JourneyProgress._(this.catalog, Map<String, LevelProgress> levels)
    : _levels = Map.unmodifiable(levels);

  final JourneyCatalog catalog;
  final Map<String, LevelProgress> _levels;

  LevelProgress of(JourneyLevel level) => _levels[level.id]!;

  /// The first level that is open but not finished, or `null` when the whole
  /// journey is complete.
  JourneyLevel? get currentLevel {
    for (final level in catalog.levels) {
      final status = _levels[level.id]!.status;
      if (status == LevelStatus.available || status == LevelStatus.inProgress) {
        return level;
      }
    }
    return null;
  }

  int get completedLevels =>
      _levels.values.where((p) => p.status == LevelStatus.completed).length;

  int get totalStars => _levels.values.fold(0, (sum, p) => sum + p.stars);

  bool isGalaxyUnlocked(JourneyGalaxy galaxy) =>
      galaxy.levels.isNotEmpty && of(galaxy.levels.first).isPlayable;

  /// Share of the galaxy's levels that are completed, 0–1.
  double galaxyRatio(JourneyGalaxy galaxy) {
    if (galaxy.levels.isEmpty) return 0;
    final done = galaxy.levels
        .where((level) => of(level).status == LevelStatus.completed)
        .length;
    return done / galaxy.levels.length;
  }
}
