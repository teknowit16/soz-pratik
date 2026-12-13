import '../../domain/journey_models.dart';
import '../../domain/journey_progress.dart';

enum LevelAction { start, continueLevel, replay }

/// What the level sheet's primary button does for one level.
final class LevelPlan {
  const LevelPlan({required this.action, required this.exercise});

  final LevelAction action;

  /// The exercise the button opens.
  final JourneyExercise exercise;

  /// The first exercise not completed yet, else the first one. Returns `null`
  /// when the level has no exercises or is locked.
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
      return LevelPlan(action: LevelAction.replay, exercise: exercises.first);
    }
    final started = exercises.any((e) => (counts[e.id] ?? 0) > 0);
    return LevelPlan(
      action: started ? LevelAction.continueLevel : LevelAction.start,
      exercise: next,
    );
  }
}
