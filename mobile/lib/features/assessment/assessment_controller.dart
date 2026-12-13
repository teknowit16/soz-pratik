import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/features/analysis/analysis.dart';
import 'package:soz_pratik/features/audio/audio.dart';
import 'package:soz_pratik/features/profile/profile.dart';

import 'session_repository.dart';

/// Longest assessment recording.
const recordingLimit = Duration(seconds: 30);

final assessmentProvider = NotifierProvider.autoDispose
    .family<AssessmentController, AssessmentState, Object>(
      AssessmentController.new,
    );

enum AssessmentPhase { ready, starting, recording, preview, working }

/// What went wrong, for the screen to describe in the active language.
enum AssessmentIssue {
  permissionDenied,
  permissionBlocked,
  unsupported,
  startFailed,
  recordingFailed,
  tooShort,
  discardFailed,
  saveFailed,
  draftCleanupFailed,
  settingsUnavailable,
  analysisFailed,
}

final class AssessmentState {
  const AssessmentState({
    this.phase = AssessmentPhase.ready,
    this.audio,
    this.elapsed = Duration.zero,
    this.issue,
    this.analysisFailure,
  });

  final AssessmentPhase phase;
  final TakeInfo? audio;
  final Duration elapsed;
  final AssessmentIssue? issue;
  final AnalysisFailureReason? analysisFailure;

  bool get isBusy =>
      phase == AssessmentPhase.working || phase == AssessmentPhase.starting;

  bool get settingsRequired =>
      issue == AssessmentIssue.permissionBlocked ||
      issue == AssessmentIssue.settingsUnavailable;
}

class AssessmentController extends Notifier<AssessmentState> {
  AssessmentController(Object route);

  late final TakeStore _drafts;
  late final TakeStore _takes;
  late final CaptureController _capture;
  String _draftId = newTakeId();
  String? _retainedId;
  TakeInfo? _audio;
  AssessmentIssue? _issue;
  AnalysisFailureReason? _analysisFailure;
  bool _working = false;
  bool _disposed = false;
  SessionRecord? _pendingSave;
  Future<void>? _inFlight;

  @override
  AssessmentState build() {
    _drafts = ref.read(draftTakeStoreProvider);
    _takes = ref.read(takeStoreProvider);
    _capture = CaptureController(
      recorder: ref.read(voiceRecorderFactoryProvider)(),
      focus: ref.read(audioFocusProvider),
      maxDuration: recordingLimit,
      onTake: _saveDraft,
    )..addListener(_sync);
    ref.onDispose(() {
      _disposed = true;
      _capture.removeListener(_sync);
      _capture.dispose();
      unawaited(_cleanup());
    });
    return const AssessmentState();
  }

  /// Live microphone level while recording, in dBFS.
  ValueListenable<double> get level => _capture.level;

  Future<void> start() {
    if (state.isBusy || state.phase == AssessmentPhase.recording) {
      return Future.value();
    }
    _issue = null;
    _analysisFailure = null;
    return _capture.start();
  }

  Future<void> stop() {
    if (state.phase != AssessmentPhase.recording) return Future.value();
    return _capture.stop();
  }

  Future<void> _saveDraft(RecordedTake take) async {
    try {
      _audio = await _drafts.save(_draftId, take.wav);
      _pendingSave = null;
    } catch (_) {
      _issue = AssessmentIssue.recordingFailed;
    }
  }

  Future<void> discard() {
    if (state.isBusy || state.phase == AssessmentPhase.recording) {
      return Future.value();
    }
    return _track(_discard());
  }

  Future<void> _discard() async {
    _capture.dismissIssue();
    _working = true;
    _sync();
    try {
      await _discardFiles();
      _audio = null;
      _issue = null;
    } catch (_) {
      _issue = AssessmentIssue.discardFailed;
    } finally {
      _working = false;
      _sync();
    }
  }

  Future<void> openSettings() async {
    if (state.isBusy || state.phase == AssessmentPhase.recording) return;
    if (await _capture.openSettings()) return;
    if (_disposed) return;
    _issue = AssessmentIssue.settingsUnavailable;
    _sync();
  }

  Future<SessionRecord?> submit({
    required String? exerciseTitle,
    required bool consentedToSendThisRecording,
  }) {
    if (state.isBusy || state.phase == AssessmentPhase.recording) {
      return Future.value();
    }
    final audio = _audio;
    if (exerciseTitle != null && audio == null) return Future.value();
    return _track(_submit(exerciseTitle, audio, consentedToSendThisRecording));
  }

  Future<SessionRecord?> _submit(
    String? exerciseTitle,
    TakeInfo? audio,
    bool consented,
  ) async {
    _capture.dismissIssue();
    _working = true;
    _issue = null;
    _analysisFailure = null;
    _sync();
    try {
      final repository = ref.read(sessionRepositoryProvider);
      final previous = _pendingSave;
      final pending =
          previous != null && previous.report.isExample == !consented
          ? previous
          : null;
      final SessionRecord result;
      if (pending != null) {
        result = pending;
      } else {
        final StutterAnalysisService service;
        if (consented) {
          final config =
              ref.read(analysisConfigProvider).asData?.value ??
              const AnalysisConfig.disabled();
          service = ProxyStutterAnalysisService(
            config: config,
            takes: _drafts,
            clientFactory: ref.read(analysisHttpClientFactoryProvider),
            hasConsent: () =>
                !_disposed && ref.read(speechAnalysisAllowedProvider),
          );
        } else {
          service = const ExampleStutterAnalysisService();
        }
        final report = await service.analyze(audio);
        if (_disposed) return null;
        result = _pendingSave = SessionRecord(
          id: audio?.takeId ?? newTakeId(),
          createdAt: DateTime.now(),
          report: report,
          exerciseTitle: exerciseTitle,
        );
      }
      TakeInfo? retained;
      if (audio != null && ref.read(localAudioAllowedProvider)) {
        _retainedId = audio.takeId;
        retained = await _takes.save(
          audio.takeId,
          await _drafts.read(audio.takeId),
        );
        if (_disposed) return null;
        if (!ref.read(localAudioAllowedProvider)) retained = null;
      }
      if (retained == null) await _discardRetained();
      if (_disposed) return null;
      final record = SessionRecord(
        id: result.id,
        createdAt: result.createdAt,
        report: result.report,
        exerciseTitle: result.exerciseTitle,
        audio: retained,
      );
      await repository.save(record);
      _retainedId = null;
      try {
        await _discardDraft();
        _audio = null;
        _draftId = newTakeId();
      } catch (_) {
        // The result is committed. A cache copy may remain; keep the preview
        // so the next action or route disposal can retry.
        _pendingSave = null;
        _issue = AssessmentIssue.draftCleanupFailed;
      }
      return record;
    } on AnalysisFailure catch (failure) {
      _issue = AssessmentIssue.analysisFailed;
      _analysisFailure = failure.reason;
    } catch (_) {
      _issue = AssessmentIssue.saveFailed;
    } finally {
      _working = false;
      _sync();
    }
    return null;
  }

  void _sync() {
    if (_disposed) return;
    final capture = _capture.state;
    final issue = _issue ?? _captureIssue(capture.issue);
    final audio = _audio;
    final phase = switch (capture.phase) {
      CapturePhase.requesting => AssessmentPhase.starting,
      CapturePhase.recording => AssessmentPhase.recording,
      CapturePhase.finishing => AssessmentPhase.working,
      CapturePhase.idle =>
        _working
            ? AssessmentPhase.working
            : audio == null
            ? AssessmentPhase.ready
            : AssessmentPhase.preview,
    };
    state = AssessmentState(
      phase: phase,
      audio: audio,
      elapsed: capture.elapsed,
      issue: issue,
      analysisFailure: _analysisFailure,
    );
  }

  static AssessmentIssue? _captureIssue(CaptureIssue? issue) => switch (issue) {
    null => null,
    CaptureIssue.denied => AssessmentIssue.permissionDenied,
    CaptureIssue.blocked => AssessmentIssue.permissionBlocked,
    CaptureIssue.unsupported => AssessmentIssue.unsupported,
    CaptureIssue.startFailed => AssessmentIssue.startFailed,
    CaptureIssue.captureFailed => AssessmentIssue.recordingFailed,
    CaptureIssue.tooShort => AssessmentIssue.tooShort,
  };

  Future<T> _track<T>(Future<T> task) {
    _inFlight = task.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return task;
  }

  Future<void> _discardFiles() async {
    await _discardRetained();
    await _discardDraft();
    _pendingSave = null;
    _draftId = newTakeId();
  }

  Future<void> _discardDraft() => _drafts.delete(_draftId);

  Future<void> _discardRetained() async {
    final retained = _retainedId;
    if (retained != null) {
      await _takes.delete(retained);
      _retainedId = null;
    }
  }

  Future<void> _cleanup() async {
    try {
      await _inFlight;
    } finally {
      try {
        await _discardDraft();
      } catch (_) {
        // This route is gone; there is no UI to report a cleanup error to.
      }
    }
  }
}
