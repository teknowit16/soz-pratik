import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/features/analysis/analysis.dart';
import 'package:soz_pratik/features/audio/audio.dart';
import 'package:soz_pratik/features/profile/profile.dart';

import 'session_repository.dart';

final assessmentProvider = NotifierProvider.autoDispose
    .family<AssessmentController, AssessmentState, Object>(
      AssessmentController.new,
    );

enum AssessmentPhase { ready, starting, recording, preview, working }

final class AssessmentState {
  const AssessmentState({
    this.phase = AssessmentPhase.ready,
    this.audio,
    this.elapsed = Duration.zero,
    this.error,
    this.settingsRequired = false,
  });

  final AssessmentPhase phase;
  final RecordedAudio? audio;
  final Duration elapsed;
  final String? error;
  final bool settingsRequired;

  bool get isBusy =>
      phase == AssessmentPhase.working || phase == AssessmentPhase.starting;
}

class AssessmentController extends Notifier<AssessmentState> {
  AssessmentController(Object route);

  late final AudioStore _store;
  late final AudioCapture _capture;
  Timer? _timer;
  final _stopwatch = Stopwatch();
  String? _draftFile;
  bool _disposed = false;
  Future<void>? _inFlight;
  SessionRecord? _pendingSave;
  bool _backgrounded = false;

  @override
  AssessmentState build() {
    _store = ref.read(audioStoreProvider);
    _capture = ref.read(audioCaptureFactoryProvider)();
    ref.onDispose(() {
      _disposed = true;
      _timer?.cancel();
      unawaited(_cleanup());
    });
    return const AssessmentState();
  }

  Future<void> start() {
    if (state.isBusy || state.phase == AssessmentPhase.recording) {
      return Future.value();
    }
    return _track(_start());
  }

  Future<void> _start() async {
    final previous = state.audio;
    state = const AssessmentState(phase: AssessmentPhase.starting);
    var pendingFileCreated = false;
    try {
      final permission = await _capture.requestMicrophone();
      if (_disposed) return;
      if (permission != MicrophoneAccess.granted) {
        _ready(
          audio: previous,
          error: permission == MicrophoneAccess.settingsRequired
              ? 'Mikrofon izni kapalı. Kayıt almak için uygulama ayarlarından izin ver.'
              : 'Mikrofon izni verilmedi. İstersen tekrar dene.',
          settingsRequired: permission == MicrophoneAccess.settingsRequired,
        );
        return;
      }
      if (_backgrounded) {
        _ready(audio: previous);
        return;
      }
      await _discardFile();
      if (_disposed) return;
      final name = _draftFile = _store.newFileName();
      pendingFileCreated = true;
      final path = await _store.createPath(name);
      if (_disposed) return;
      await _capture.start(path);
      if (_disposed) return;
      if (_backgrounded) {
        await _abortCapture();
        _ready(error: 'Kayıt kesildi. Yeni bir kayıt alabilirsin.');
        return;
      }
      _stopwatch
        ..reset()
        ..start();
      state = const AssessmentState(phase: AssessmentPhase.recording);
      _timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
        if (_stopwatch.elapsed >= recordingLimit) {
          unawaited(stop());
        } else {
          state = AssessmentState(
            phase: AssessmentPhase.recording,
            elapsed: _stopwatch.elapsed,
          );
        }
      });
    } catch (_) {
      if (pendingFileCreated) await _abortCapture();
      _ready(
        audio: _draftFile == previous?.fileName ? previous : null,
        error: 'Kayıt başlatılamadı. Mikrofonu kontrol edip tekrar dene.',
      );
    }
  }

  void updateAppVisibility({required bool backgrounded}) {
    _backgrounded = backgrounded;
    if (backgrounded && state.phase == AssessmentPhase.recording) {
      unawaited(stop());
    }
  }

  Future<void> stop() {
    if (state.phase != AssessmentPhase.recording) return Future.value();
    return _track(_stop());
  }

  Future<void> _stop() async {
    _timer?.cancel();
    _stopwatch.stop();
    state = const AssessmentState(phase: AssessmentPhase.working);
    try {
      final stopped = await _capture.stop();
      if (!stopped) throw const FormatException('Kayıt tamamlanmadı.');
      final audio = await _store.inspect(_draftFile!);
      _ready(audio: audio);
    } catch (_) {
      await _abortCapture();
      _ready(
        error: 'Kayıt tamamlanamadı. Mikrofonu kontrol edip yeniden kaydet.',
      );
    }
  }

  Future<void> discard() {
    if (state.isBusy || state.phase == AssessmentPhase.recording) {
      return Future.value();
    }
    return _track(_discard());
  }

  Future<void> _discard() async {
    final audio = state.audio;
    state = const AssessmentState(phase: AssessmentPhase.working);
    try {
      await _discardFile();
      _ready();
    } catch (_) {
      _ready(audio: audio, error: 'Kayıt silinemedi. Yeniden dene.');
    }
  }

  Future<void> openSettings() async {
    if (state.isBusy || state.phase == AssessmentPhase.recording) return;
    final audio = state.audio;
    try {
      if (await _capture.openMicrophoneSettings()) return;
    } catch (_) {
      // Some platforms don't provide a settings entry point.
    }
    if (_disposed || state.isBusy || state.phase == AssessmentPhase.recording) {
      return;
    }
    _ready(
      audio: audio,
      settingsRequired: true,
      error:
          'Ayarlar açılamadı. Mikrofon iznini cihaz ayarlarından açabilirsin.',
    );
  }

  Future<SessionRecord?> submit({
    required String? exerciseTitle,
    required bool consentedToSendThisRecording,
  }) {
    if (state.isBusy || state.phase == AssessmentPhase.recording) {
      return Future.value();
    }
    final audio = state.audio;
    if (exerciseTitle != null && audio == null) return Future.value();
    return _track(_submit(exerciseTitle, audio, consentedToSendThisRecording));
  }

  Future<SessionRecord?> _submit(
    String? exerciseTitle,
    RecordedAudio? audio,
    bool consented,
  ) async {
    state = const AssessmentState(phase: AssessmentPhase.working);
    try {
      final repository = ref.read(sessionRepositoryProvider);
      final previous = _pendingSave;
      final pending =
          previous != null && previous.report.isExample == !consented
          ? previous
          : null;
      final SessionRecord record;
      if (pending != null) {
        record = pending;
      } else {
        final StutterAnalysisService service;
        if (consented) {
          final config =
              ref.read(analysisConfigProvider).asData?.value ??
              const AnalysisConfig.disabled();
          service = ProxyStutterAnalysisService(
            config: config,
            audioStore: _store,
            clientFactory: ref.read(analysisHttpClientFactoryProvider),
            hasConsent: () =>
                !_disposed && ref.read(speechAnalysisAllowedProvider),
          );
        } else {
          service = const ExampleStutterAnalysisService();
        }
        final report = await service.analyze(audio);
        if (_disposed) return null;
        record = _pendingSave = SessionRecord(
          id: audio?.fileName ?? _store.newFileName(),
          createdAt: DateTime.now(),
          report: report,
          audio: audio,
          exerciseTitle: exerciseTitle,
        );
      }
      await repository.save(record);
      _pendingSave = null;
      _draftFile = null;
      _ready();
      return record;
    } on AnalysisFailure catch (failure) {
      _ready(audio: audio, error: failure.message);
    } catch (_) {
      _ready(
        audio: audio,
        error: 'Sonuç kaydedilemedi. Kaydın cihazında; tekrar dene.',
      );
    }
    return null;
  }

  void _ready({
    RecordedAudio? audio,
    String? error,
    bool settingsRequired = false,
  }) {
    if (_disposed) return;
    state = AssessmentState(
      phase: audio == null ? AssessmentPhase.ready : AssessmentPhase.preview,
      audio: audio,
      error: error,
      settingsRequired: settingsRequired,
    );
  }

  Future<T> _track<T>(Future<T> task) {
    _inFlight = task.then<void>((_) {});
    return task;
  }

  Future<void> _discardFile() async {
    final fileName = _draftFile;
    if (fileName != null) {
      await _store.delete(fileName);
      _draftFile = null;
    }
    _pendingSave = null;
  }

  Future<void> _abortCapture() async {
    try {
      await _capture.cancel();
    } catch (_) {
      try {
        await _capture.dispose();
      } catch (_) {
        // A missing/disconnected native recorder can no longer be stopped.
      }
    }
    try {
      await _discardFile();
    } catch (_) {
      // Keep the draft reference so the next attempt or disposal retries.
    }
  }

  Future<void> _cleanup() async {
    try {
      await _inFlight;
    } finally {
      await _abortCapture();
      try {
        await _capture.dispose();
      } catch (_) {
        // This route is gone; no UI remains to surface a native disposal error.
      }
    }
  }
}
