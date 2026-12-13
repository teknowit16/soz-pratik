import 'exercise_run.dart';

enum RunnerPhase { intro, playing, completion }

enum SaveStatus { idle, saving, saved, failed }

/// What closing the runner should do in the current state.
enum LeaveDecision {
  /// Nothing started yet; close without a result.
  leaveNow,

  /// Progress is saved; close and report success.
  leaveSaved,

  /// The exercise is in progress; ask before discarding it.
  confirmDiscardProgress,

  /// The result is not saved yet; ask before discarding it.
  confirmDiscardResult,

  /// A save is in flight; closing would race it, so wait.
  wait,
}

/// The runner's phase and save state machine: intro → playing → completion,
/// with the result saved exactly once (retries only after a failure).
final class RunnerFlow {
  RunnerPhase _phase = RunnerPhase.intro;
  SaveStatus _save = SaveStatus.idle;
  ExerciseOutcome? _outcome;
  int _saveAttempts = 0;

  RunnerPhase get phase => _phase;
  SaveStatus get saveStatus => _save;
  ExerciseOutcome? get outcome => _outcome;
  int get saveAttempts => _saveAttempts;

  bool start() {
    if (_phase != RunnerPhase.intro) return false;
    _phase = RunnerPhase.playing;
    return true;
  }

  /// Accepts the player's outcome once; later calls are ignored.
  bool complete(ExerciseOutcome outcome) {
    if (_phase != RunnerPhase.playing) return false;
    _outcome = outcome;
    _phase = RunnerPhase.completion;
    return true;
  }

  /// Whether a save may start now. Marks the flow as saving when it may.
  bool beginSave() {
    if (_phase != RunnerPhase.completion) return false;
    if (_save == SaveStatus.saving || _save == SaveStatus.saved) return false;
    _save = SaveStatus.saving;
    _saveAttempts++;
    return true;
  }

  void saveSucceeded() {
    if (_save == SaveStatus.saving) _save = SaveStatus.saved;
  }

  void saveFailed() {
    if (_save == SaveStatus.saving) _save = SaveStatus.failed;
  }

  LeaveDecision get leaveDecision => switch (_phase) {
    RunnerPhase.intro => LeaveDecision.leaveNow,
    RunnerPhase.playing => LeaveDecision.confirmDiscardProgress,
    RunnerPhase.completion => switch (_save) {
      SaveStatus.saved => LeaveDecision.leaveSaved,
      SaveStatus.saving => LeaveDecision.wait,
      SaveStatus.idle ||
      SaveStatus.failed => LeaveDecision.confirmDiscardResult,
    },
  };
}
