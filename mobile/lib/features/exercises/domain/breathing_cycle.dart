import 'package:soz_pratik/features/curriculum/curriculum_catalog.dart';

enum BreathPhase { inhale, hold, exhale }

typedef BreathFrame = ({
  int round,
  BreathPhase phase,
  int secondsLeft,
  double phaseProgress,
});

final class BreathingCycle {
  const BreathingCycle(this.parameters);

  final BreathingParameters parameters;

  int get roundSeconds =>
      parameters.inhaleSeconds +
      parameters.holdSeconds +
      parameters.exhaleSeconds;

  Duration get duration => Duration(seconds: roundSeconds * parameters.rounds);

  BreathFrame frameAt(Duration elapsed) {
    final total = duration.inMilliseconds;
    final millis = elapsed.inMilliseconds.clamp(0, total - 1);
    final roundMillis = roundSeconds * Duration.millisecondsPerSecond;
    final round = millis ~/ roundMillis + 1;
    final withinRound = millis % roundMillis;
    final inhale = parameters.inhaleSeconds * Duration.millisecondsPerSecond;
    final hold = parameters.holdSeconds * Duration.millisecondsPerSecond;
    final exhale = parameters.exhaleSeconds * Duration.millisecondsPerSecond;
    final (phase, phaseMillis, phaseDuration) = switch (withinRound) {
      final time when time < inhale => (BreathPhase.inhale, time, inhale),
      final time when time < inhale + hold => (
        BreathPhase.hold,
        time - inhale,
        hold,
      ),
      final time => (BreathPhase.exhale, time - inhale - hold, exhale),
    };
    return (
      round: round,
      phase: phase,
      secondsLeft:
          ((phaseDuration - phaseMillis) / Duration.millisecondsPerSecond)
              .ceil(),
      phaseProgress: phaseMillis / phaseDuration,
    );
  }
}
