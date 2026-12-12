import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/features/curriculum/curriculum_catalog.dart';

import '../domain/breathing_cycle.dart';

typedef BreathingSessionKey = ({
  BreathingParameters parameters,
  Object identity,
});

final breathingPlayerProvider = NotifierProvider.autoDispose
    .family<BreathingPlayerNotifier, BreathingPlayerState, BreathingSessionKey>(
      BreathingPlayerNotifier.new,
    );

enum BreathingPlayerPhase { playing, paused, completed }

final class BreathingPlayerState {
  const BreathingPlayerState({
    required this.cycle,
    this.elapsed = Duration.zero,
    this.phase = BreathingPlayerPhase.playing,
  });

  final BreathingCycle cycle;
  final Duration elapsed;
  final BreathingPlayerPhase phase;

  BreathFrame get frame => cycle.frameAt(elapsed);
}

final class BreathingPlayerNotifier extends Notifier<BreathingPlayerState> {
  BreathingPlayerNotifier(this.session);

  final BreathingSessionKey session;

  @override
  BreathingPlayerState build() =>
      BreathingPlayerState(cycle: BreathingCycle(session.parameters));

  void advance(Duration delta) {
    if (state.phase != BreathingPlayerPhase.playing || delta <= Duration.zero) {
      return;
    }

    final cycle = state.cycle;
    final elapsed = state.elapsed + delta;
    final completed = elapsed >= cycle.duration;
    state = BreathingPlayerState(
      cycle: cycle,
      elapsed: completed ? cycle.duration : elapsed,
      phase: completed
          ? BreathingPlayerPhase.completed
          : BreathingPlayerPhase.playing,
    );
  }

  void pause() {
    if (state.phase == BreathingPlayerPhase.playing) {
      state = BreathingPlayerState(
        cycle: state.cycle,
        elapsed: state.elapsed,
        phase: BreathingPlayerPhase.paused,
      );
    }
  }

  void resume() {
    if (state.phase == BreathingPlayerPhase.paused) {
      state = BreathingPlayerState(cycle: state.cycle, elapsed: state.elapsed);
    }
  }
}
