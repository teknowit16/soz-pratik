import 'package:flutter/foundation.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import 'timed_controller.dart';

enum BreathPhase { inhale, hold, exhale, rest }

@immutable
final class BreathStep {
  const BreathStep(this.phase, this.duration);

  final BreathPhase phase;
  final Duration duration;
}

/// Where a breathing exercise is at a given moment.
@immutable
final class BreathMoment {
  const BreathMoment({
    required this.round,
    required this.rounds,
    required this.step,
    required this.phase,
    required this.phaseElapsed,
    required this.phaseDuration,
    required this.isComplete,
  });

  /// 1-based round number.
  final int round;
  final int rounds;

  /// Index of the phase across the whole session; changes on each phase.
  final int step;
  final BreathPhase phase;
  final Duration phaseElapsed;
  final Duration phaseDuration;
  final bool isComplete;

  Duration get remaining => phaseDuration - phaseElapsed;
  int get secondsLeft => isComplete ? 0 : wholeSecondsLeft(remaining);
  double get progress => fractionOf(phaseElapsed, phaseDuration);

  /// How full the lungs are, 0–1: the orb's size.
  double get lungFill => switch (phase) {
    BreathPhase.inhale => _ease(progress),
    BreathPhase.hold => 1,
    BreathPhase.exhale => 1 - _ease(progress),
    BreathPhase.rest => 0,
  };

  static double _ease(double t) => t * t * (3 - 2 * t);
}

/// The phase sequence of a [BreathingSpec]; zero-length phases are skipped.
final class BreathingSchedule {
  BreathingSchedule(BreathingSpec spec)
    : rounds = spec.rounds < 1 ? 1 : spec.rounds,
      steps = List.unmodifiable([
        for (final (phase, seconds) in [
          (BreathPhase.inhale, spec.inhaleSeconds),
          (BreathPhase.hold, spec.holdSeconds),
          (BreathPhase.exhale, spec.exhaleSeconds),
          (BreathPhase.rest, spec.restSeconds),
        ])
          if (seconds > 0) BreathStep(phase, Duration(seconds: seconds)),
      ]);

  final int rounds;
  final List<BreathStep> steps;

  Duration get roundDuration =>
      steps.fold(Duration.zero, (total, step) => total + step.duration);

  Duration get total => roundDuration * rounds;

  BreathMoment at(Duration elapsed) {
    final round = roundDuration;
    if (steps.isEmpty || round <= Duration.zero || elapsed >= total) {
      final last = steps.isEmpty
          ? const BreathStep(BreathPhase.rest, Duration.zero)
          : steps.last;
      return BreathMoment(
        round: rounds,
        rounds: rounds,
        step: rounds * steps.length,
        phase: last.phase,
        phaseElapsed: last.duration,
        phaseDuration: last.duration,
        isComplete: true,
      );
    }
    final clamped = elapsed < Duration.zero ? Duration.zero : elapsed;
    final roundIndex = clamped.inMicroseconds ~/ round.inMicroseconds;
    var within = clamped - round * roundIndex;
    for (final (index, step) in steps.indexed) {
      if (within < step.duration) {
        return BreathMoment(
          round: roundIndex + 1,
          rounds: rounds,
          step: roundIndex * steps.length + index,
          phase: step.phase,
          phaseElapsed: within,
          phaseDuration: step.duration,
          isComplete: false,
        );
      }
      within -= step.duration;
    }
    throw StateError('unreachable: elapsed within a round');
  }
}

enum BreathingStatus { ready, running, paused, complete }

/// Runs a [BreathingSchedule] in real time with pause and resume.
final class BreathingController extends TimedController {
  BreathingController(this.schedule);

  final BreathingSchedule schedule;

  Duration _elapsed = Duration.zero;
  BreathingStatus _status = BreathingStatus.ready;

  Duration get elapsed => _elapsed;
  BreathingStatus get status => _status;
  BreathMoment get moment => schedule.at(_elapsed);
  double get overallProgress => fractionOf(_elapsed, schedule.total);

  void start() {
    if (_status != BreathingStatus.ready) return;
    _status = BreathingStatus.running;
    playing = true;
  }

  void pause() {
    if (_status != BreathingStatus.running) return;
    _status = BreathingStatus.paused;
    playing = false;
  }

  void resume() {
    if (_status != BreathingStatus.paused) return;
    _status = BreathingStatus.running;
    playing = true;
  }

  void restart() {
    _elapsed = Duration.zero;
    _status = BreathingStatus.running;
    playing = true;
    notifyListeners();
  }

  @override
  void onAdvance(Duration delta) {
    _elapsed += delta;
    if (_elapsed >= schedule.total) {
      _elapsed = schedule.total;
      _status = BreathingStatus.complete;
      playing = false;
    }
  }
}
