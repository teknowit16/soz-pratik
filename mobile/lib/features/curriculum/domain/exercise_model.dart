enum ExerciseType { breathing, reading, speech }

sealed class ExerciseParameters {
  const ExerciseParameters();

  ExerciseType get type;
}

final class BreathingParameters extends ExerciseParameters {
  const BreathingParameters({
    required this.inhaleSeconds,
    required this.holdSeconds,
    required this.exhaleSeconds,
    required this.rounds,
  }) : assert(inhaleSeconds > 0),
       assert(holdSeconds > 0),
       assert(exhaleSeconds > 0),
       assert(rounds > 0);

  final int inhaleSeconds;
  final int holdSeconds;
  final int exhaleSeconds;
  final int rounds;

  @override
  ExerciseType get type => ExerciseType.breathing;
}

final class ReadingParameters extends ExerciseParameters {
  const ReadingParameters({required this.text});

  final String text;

  @override
  ExerciseType get type => ExerciseType.reading;
}

final class SpeechParameters extends ExerciseParameters {
  const SpeechParameters({required this.prompt});

  final String prompt;

  @override
  ExerciseType get type => ExerciseType.speech;
}

final class ExerciseModel {
  const ExerciseModel({
    required this.id,
    required this.title,
    required this.description,
    required this.parameters,
  });

  final String id;
  final String title;
  final String description;
  final ExerciseParameters parameters;

  ExerciseType get type => parameters.type;
}
