import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/level_meter.dart';
import '../domain/voice_recorder.dart';
import 'audio_focus.dart';

enum CapturePhase { idle, requesting, recording, finishing }

/// Why the last capture attempt did not produce a take.
enum CaptureIssue {
  /// Microphone permission refused; asking again is possible.
  denied,

  /// Permission blocked; only system or browser settings can change it.
  blocked,

  /// This device or browser cannot record here.
  unsupported,

  /// The microphone could not be opened.
  startFailed,

  /// Recording stopped with no usable audio.
  captureFailed,

  /// The take was shorter than the minimum length.
  tooShort,
}

@immutable
final class CaptureState {
  const CaptureState({
    this.phase = CapturePhase.idle,
    this.elapsed = Duration.zero,
    this.issue,
  });

  final CapturePhase phase;
  final Duration elapsed;
  final CaptureIssue? issue;

  bool get isRecording => phase == CapturePhase.recording;
  bool get isBusy =>
      phase == CapturePhase.requesting || phase == CapturePhase.finishing;
}

/// Drives one [VoiceRecorder] through permission, recording and stopping.
///
/// Recording holds app-wide [AudioFocus], so starting another recorder or
/// player (or hiding the app) stops this one and keeps its audio. Takes stop
/// on their own at [maxDuration]. [onTake] runs while the phase is still
/// [CapturePhase.finishing] and must handle its own errors.
class CaptureController extends ChangeNotifier {
  CaptureController({
    required this._recorder,
    required this._focus,
    required this.maxDuration,
    this.keepAudio = true,
    this.minDuration = const Duration(milliseconds: 500),
    this.tick = const Duration(milliseconds: 100),
    this.onTake,
    this.onLevel,
  });

  final VoiceRecorder _recorder;
  final AudioFocus _focus;
  final Duration maxDuration;
  final bool keepAudio;
  final Duration minDuration;
  final Duration tick;
  final Future<void> Function(RecordedTake take)? onTake;
  final void Function(LevelFrame frame)? onLevel;

  final _level = ValueNotifier<double>(silenceDb);
  CaptureState _state = const CaptureState();
  Timer? _timer;
  int _ticks = 0;
  int _session = 0;
  bool _disposed = false;

  CaptureState get state => _state;

  /// The latest RMS level in dBFS while recording; [silenceDb] otherwise.
  ValueListenable<double> get level => _level;

  Future<void> start() async {
    if (_disposed || _state.phase != CapturePhase.idle) return;
    final session = ++_session;
    _set(const CaptureState(phase: CapturePhase.requesting));
    MicAccess access;
    try {
      access = await _recorder.requestAccess();
    } catch (_) {
      access = MicAccess.unsupported;
    }
    if (!_current(session)) return;
    if (access != MicAccess.granted) {
      _set(CaptureState(issue: _issueFor(access)));
      return;
    }
    if (!_focus.acquire(this, _focusLost)) {
      _set(const CaptureState());
      return;
    }
    try {
      await _recorder.start(
        keepAudio: keepAudio,
        onLevel: _frame,
        onInterrupted: () => unawaited(stop()),
      );
    } catch (_) {
      _focus.release(this);
      await _cancelRecorder();
      if (_current(session)) {
        _set(const CaptureState(issue: CaptureIssue.startFailed));
      }
      return;
    }
    if (!_current(session)) {
      _focus.release(this);
      await _cancelRecorder();
      return;
    }
    if (!_focus.isHeldBy(this)) {
      // Focus moved on while the microphone opened.
      await _cancelRecorder();
      _set(const CaptureState());
      return;
    }
    _ticks = 0;
    _timer = Timer.periodic(tick, (_) => _tick());
    _set(const CaptureState(phase: CapturePhase.recording));
  }

  /// Stops recording and hands the take to [onTake].
  Future<void> stop() async {
    if (_disposed || _state.phase != CapturePhase.recording) return;
    final session = _session;
    _timer?.cancel();
    _set(CaptureState(phase: CapturePhase.finishing, elapsed: _state.elapsed));
    _level.value = silenceDb;
    RecordedTake? take;
    try {
      take = await _recorder.stop();
    } catch (_) {
      await _cancelRecorder();
      _focus.release(this);
      if (_current(session)) {
        _set(const CaptureState(issue: CaptureIssue.captureFailed));
      }
      return;
    }
    _focus.release(this);
    if (!_current(session)) return;
    if (!keepAudio) {
      _set(const CaptureState());
      return;
    }
    if (take == null) {
      _set(const CaptureState(issue: CaptureIssue.captureFailed));
      return;
    }
    if (take.duration < minDuration) {
      _set(const CaptureState(issue: CaptureIssue.tooShort));
      return;
    }
    try {
      await onTake?.call(take);
    } catch (_) {
      // The owner reports its own save errors.
    }
    if (_current(session)) _set(const CaptureState());
  }

  /// Abandons a permission request or recording and discards its audio.
  Future<void> cancel() async {
    if (_disposed) return;
    switch (_state.phase) {
      case CapturePhase.idle:
        if (_state.issue != null) _set(const CaptureState());
      case CapturePhase.requesting:
        _session++;
        _set(const CaptureState());
      case CapturePhase.recording:
        _session++;
        _timer?.cancel();
        _level.value = silenceDb;
        _set(const CaptureState(phase: CapturePhase.finishing));
        await _cancelRecorder();
        _focus.release(this);
        if (!_disposed) _set(const CaptureState());
      case CapturePhase.finishing:
        break;
    }
  }

  /// Clears a reported [CaptureIssue].
  void dismissIssue() {
    if (_state.issue != null && _state.phase == CapturePhase.idle) {
      _set(const CaptureState());
    }
  }

  Future<bool> openSettings() async {
    try {
      return await _recorder.openSettings();
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _session++;
    _timer?.cancel();
    _focus.release(this);
    unawaited(_shutDown());
    _level.dispose();
    super.dispose();
  }

  Future<void> _shutDown() async {
    await _cancelRecorder();
    try {
      await _recorder.dispose();
    } catch (_) {
      // Nothing is left to report to once the owner is gone.
    }
  }

  void _focusLost() {
    switch (_state.phase) {
      case CapturePhase.recording:
        unawaited(stop());
      case CapturePhase.requesting:
        unawaited(cancel());
      case CapturePhase.idle:
      case CapturePhase.finishing:
        break;
    }
  }

  void _tick() {
    if (_disposed || _state.phase != CapturePhase.recording) return;
    final elapsed = tick * ++_ticks;
    if (elapsed >= maxDuration) {
      _set(CaptureState(phase: CapturePhase.recording, elapsed: maxDuration));
      unawaited(stop());
    } else {
      _set(CaptureState(phase: CapturePhase.recording, elapsed: elapsed));
    }
  }

  void _frame(LevelFrame frame) {
    if (_disposed || _state.phase != CapturePhase.recording) return;
    _level.value = frame.rmsDb;
    onLevel?.call(frame);
  }

  Future<void> _cancelRecorder() async {
    try {
      await _recorder.cancel();
    } catch (_) {
      // A disconnected microphone cannot be stopped any further.
    }
  }

  bool _current(int session) => !_disposed && session == _session;

  void _set(CaptureState state) {
    if (_disposed) return;
    _state = state;
    notifyListeners();
  }

  static CaptureIssue _issueFor(MicAccess access) => switch (access) {
    MicAccess.denied => CaptureIssue.denied,
    MicAccess.blocked => CaptureIssue.blocked,
    MicAccess.unsupported || MicAccess.granted => CaptureIssue.unsupported,
  };
}
