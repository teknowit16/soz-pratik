import '../../domain/journey_models.dart';
import '../../domain/journey_progress.dart';

enum LevelAction { start, continueLevel, replay }

/// What the level sheet's primary button does for one level.
final class LevelPlan {
  const LevelPlan({required this.action, required this.exercise});

  final LevelAction action;

  /// The exercise the button opens.
  final JourneyExercise exercise;

  /// The first exercise not completed yet. Once every exercise is done, the
  /// least-repeated one (the first on ties), because a star needs the whole
  /// level replayed and always reopening the first exercise would never earn
  /// it. Returns `null` when the level has no exercises or is locked.
  static LevelPlan? of(LevelProgress progress, Map<String, int> counts) {
    final exercises = progress.level.exercises;
    if (exercises.isEmpty || progress.status == LevelStatus.locked) return null;
    JourneyExercise? next;
    for (final exercise in exercises) {
      if ((counts[exercise.id] ?? 0) == 0) {
        next = exercise;
        break;
      }
    }
    if (next == null) {
      var least = exercises.first;
      for (final exercise in exercises) {
        if ((counts[exercise.id] ?? 0) < (counts[least.id] ?? 0)) {
          least = exercise;
        }
      }
      return LevelPlan(action: LevelAction.replay, exercise: least);
    }
    final started = exercises.any((e) => (counts[e.id] ?? 0) > 0);
    return LevelPlan(
      action: started ? LevelAction.continueLevel : LevelAction.start,
      exercise: next,
    );
  }
}
