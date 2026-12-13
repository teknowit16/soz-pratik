/// A monotonic time source; injectable so active-time tests are exact.
abstract interface class MonotonicClock {
  Duration get now;
}

final class StopwatchClock implements MonotonicClock {
  StopwatchClock() : _stopwatch = Stopwatch()..start();

  final Stopwatch _stopwatch;

  @override
  Duration get now => _stopwatch.elapsed;
}

/// Measures time actually spent on an exercise: it starts when the player
/// opens, pauses while the app is in the background and stops at finish.
final class ActiveTimeTracker {
  ActiveTimeTracker(this._clock);

  final MonotonicClock _clock;
  Duration _accumulated = Duration.zero;
  Duration? _runningSince;
  bool _started = false;
  bool _stopped = false;

  bool get isRunning => _runningSince != null;

  Duration get elapsed {
    final since = _runningSince;
    return since == null ? _accumulated : _accumulated + (_clock.now - since);
  }

  void start() {
    if (_started) return;
    _started = true;
    _runningSince = _clock.now;
  }

  void pause() {
    final since = _runningSince;
    if (since == null) return;
    _accumulated += _clock.now - since;
    _runningSince = null;
  }

  /// Resumes after [pause]; does nothing before [start] or after [stop].
  void resume() {
    if (!_started || _stopped || _runningSince != null) return;
    _runningSince = _clock.now;
  }

  Duration stop() {
    pause();
    _stopped = true;
    return _accumulated;
  }
}
