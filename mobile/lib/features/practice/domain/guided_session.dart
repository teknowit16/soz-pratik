import 'package:soz_pratik/features/journey/journey.dart';

import 'timed_controller.dart';

enum GuidedStatus { running, paused, complete }

/// Timed steps that advance on their own; the user can pause, skip ahead or
/// go back a step at any time.
final class GuidedController extends TimedController {
  GuidedController(this.spec) {
    if (spec.steps.isEmpty) {
      _status = GuidedStatus.complete;
    } else {
      playing = true;
    }
  }

  final GuidedSpec spec;

  int _index = 0;
  Duration _stepElapsed = Duration.zero;
  GuidedStatus _status = GuidedStatus.running;

  int get index => _index;
  int get stepCount => spec.steps.length;
  GuidedStatus get status => _status;
  bool get isComplete => _status == GuidedStatus.complete;

  Duration get stepDuration => _durationOf(_index);
  Duration get stepElapsed => _stepElapsed;
  Duration get stepRemaining => stepDuration - _stepElapsed;
  int get secondsLeft => isComplete ? 0 : wholeSecondsLeft(stepRemaining);
  double get stepProgress =>
      isComplete ? 1 : fractionOf(_stepElapsed, stepDuration);

  /// Share of all steps completed, counting the current step's progress.
  double get overallProgress {
    if (isComplete || stepCount == 0) return 1;
    final total = spec.totalDuration;
    var done = _stepElapsed;
    for (var i = 0; i < _index; i++) {
      done += _durationOf(i);
    }
    return fractionOf(done, total);
  }

  Duration _durationOf(int index) => index < 0 || index >= stepCount
      ? Duration.zero
      : Duration(seconds: spec.steps[index].seconds);

  void pause() {
    if (_status != GuidedStatus.running) return;
    _status = GuidedStatus.paused;
    playing = false;
  }

  void resume() {
    if (_status != GuidedStatus.paused) return;
    _status = GuidedStatus.running;
    playing = true;
  }

  void togglePause() => _status == GuidedStatus.running ? pause() : resume();

  /// Jumps to the next step, or completes after the last one.
  void skip() {
    if (isComplete) return;
    _goTo(_index + 1);
    notifyListeners();
  }

  /// Goes back one step, or restarts the first step. From the completed
  /// state it reopens the last step.
  void back() {
    if (stepCount == 0) return;
    if (isComplete) {
      _index = stepCount - 1;
      _stepElapsed = Duration.zero;
      _status = GuidedStatus.running;
      playing = true;
    } else {
      _goTo(_index > 0 ? _index - 1 : 0);
    }
    notifyListeners();
  }

  void restart() {
    if (stepCount == 0) return;
    _index = 0;
    _stepElapsed = Duration.zero;
    _status = GuidedStatus.running;
    playing = true;
    notifyListeners();
  }

  void _goTo(int index) {
    _stepElapsed = Duration.zero;
    if (index >= stepCount) {
      _index = stepCount - 1;
      _stepElapsed = stepDuration;
      _status = GuidedStatus.complete;
      playing = false;
    } else {
      _index = index;
    }
  }

  @override
  void onAdvance(Duration delta) {
    _stepElapsed += delta;
    while (!isComplete && _stepElapsed >= stepDuration) {
      final overflow = _stepElapsed - stepDuration;
      _goTo(_index + 1);
      if (!isComplete) _stepElapsed = overflow;
    }
  }
}
