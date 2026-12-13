import 'package:flutter/foundation.dart';

/// Shared play/pause bookkeeping for time-driven practice controllers.
///
/// Controllers never read a clock themselves: the widget layer feeds elapsed
/// frame time through [advance] (see `PlaybackTicker`), and tests call
/// [advance] directly with exact durations.
abstract class TimedController extends ChangeNotifier {
  bool _playing = false;
  bool _disposed = false;

  bool get isPlaying => _playing;

  @protected
  set playing(bool value) {
    if (_playing == value) return;
    _playing = value;
    notifyListeners();
  }

  /// Moves the controller forward by [delta] of real time while playing.
  void advance(Duration delta) {
    if (!_playing || delta <= Duration.zero || _disposed) return;
    onAdvance(delta);
    notifyListeners();
  }

  @protected
  void onAdvance(Duration delta);

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Clamps a fraction to 0–1, treating an empty span as complete.
double fractionOf(Duration part, Duration whole) {
  if (whole <= Duration.zero) return 1;
  return (part.inMicroseconds / whole.inMicroseconds).clamp(0.0, 1.0);
}

/// Whole seconds left, rounded up so a countdown shows "1" until it ends.
int wholeSecondsLeft(Duration remaining) {
  if (remaining <= Duration.zero) return 0;
  return (remaining.inMicroseconds + Duration.microsecondsPerSecond - 1) ~/
      Duration.microsecondsPerSecond;
}
