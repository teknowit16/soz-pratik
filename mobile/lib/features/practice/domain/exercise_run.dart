import 'package:flutter/foundation.dart';
import 'package:soz_pratik/features/journey/journey.dart';

@immutable
final class ExerciseOutcome {
  const ExerciseOutcome({this.selfRating});

  /// Camperdown 0–8 score when the player collected one.
  final int? selfRating;
}

/// Hands one exercise to its player. A player calls [finish] once, when the
/// user has done the exercise; the runner records progress and shows results.
final class ExerciseRun {
  ExerciseRun({
    required this.exercise,
    required this.level,
    required this._onFinished,
  });

  final JourneyExercise exercise;
  final JourneyLevel level;
  final ValueChanged<ExerciseOutcome> _onFinished;
  bool _finished = false;

  bool get isFinished => _finished;

  void finish([ExerciseOutcome outcome = const ExerciseOutcome()]) {
    if (_finished) return;
    _finished = true;
    _onFinished(outcome);
  }
}
