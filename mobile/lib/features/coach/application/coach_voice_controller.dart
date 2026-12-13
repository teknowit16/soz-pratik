import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/features/audio/audio.dart';

import '../domain/coach_models.dart';
import 'chat_controller.dart';
import 'coach_providers.dart';

/// Longest voice message; keeps uploads small and the transcript short.
const coachVoiceMaxDuration = Duration(seconds: 60);

enum CoachVoicePhase { idle, requesting, recording, transcribing }

enum CoachSpeechPhase { idle, loading, playing }

/// Why the last voice action did not work, other than a [CoachException].
enum CoachVoiceIssue {
  micDenied,
  micBlocked,
  micUnsupported,
  micFailed,
  tooShort,
}

@immutable
final class CoachVoiceState {
  const CoachVoiceState({
    this.phase = CoachVoicePhase.idle,
    this.elapsed = Duration.zero,
    this.issue,
    this.failure,
    this.speech = CoachSpeechPhase.idle,
    this.speechText,
  });

  final CoachVoicePhase phase;
  final Duration elapsed;
  final CoachVoiceIssue? issue;
  final CoachException? failure;
  final CoachSpeechPhase speech;

  /// The reply being fetched or played.
  final String? speechText;

  bool get isRecording => phase == CoachVoicePhase.recording;
  bool get isBusy => phase != CoachVoicePhase.idle;
  bool get hasProblem => issue != null || failure != null;

  CoachVoiceState copyWith({
    CoachVoicePhase? phase,
    Duration? elapsed,
    CoachVoiceIssue? Function()? issue,
    CoachException? Function()? failure,
    CoachSpeechPhase? speech,
    String? Function()? speechText,
  }) => CoachVoiceState(
    phase: phase ?? this.phase,
    elapsed: elapsed ?? this.elapsed,
    issue: issue == null ? this.issue : issue(),
    failure: failure == null ? this.failure : failure(),
    speech: speech ?? this.speech,
    speechText: speechText == null ? this.speechText : speechText(),
  );
}

/// Whether the partner's replies are read aloud after a voice message.
final coachRepliesAloudProvider = NotifierProvider<CoachRepliesAloud, bool>(
  CoachRepliesAloud.new,
);

class CoachRepliesAloud extends Notifier<bool> {
  @override
  bool build() => true;

  void set({required bool value}) => state = value;
}

final coachVoiceProvider = NotifierProvider.autoDispose
    .family<CoachVoiceController, CoachVoiceState, ChatConfig>(
      CoachVoiceController.new,
    );

/// Voice for one conversation: records the user, has the AI transcribe it,
/// sends the transcript as the next message, and reads the partner's reply
/// aloud with the server's text-to-speech.
class CoachVoiceController extends Notifier<CoachVoiceState> {
  CoachVoiceController(this.config);

  final ChatConfig config;

  late final CaptureController _capture;
  late final AudioFocus _focus;
  late final SpeechClips _clips;
  TakePlayer? _player;
  StreamSubscription<PlayerSnapshot>? _snapshots;
  Uri? _clip;
  int _speechRun = 0;

  @override
  CoachVoiceState build() {
    _focus = ref.read(audioFocusProvider);
    _clips = ref.read(speechClipsProvider);
    _capture = CaptureController(
      recorder: ref.read(voiceRecorderFactoryProvider)(),
      focus: _focus,
      maxDuration: coachVoiceMaxDuration,
      minDuration: const Duration(milliseconds: 600),
      onTake: _onTake,
    )..addListener(_syncCapture);

    ref.listen(chatControllerProvider(config), _onChat);
    ref.onDispose(() {
      _capture
        ..removeListener(_syncCapture)
        ..dispose();
      _speechRun++;
      _focus.release(this);
      unawaited(_detachPlayer()());
    });
    return const CoachVoiceState();
  }

  Future<bool> openMicrophoneSettings() => _capture.openSettings();

  /// Starts recording; the caller has already obtained AI consent.
  Future<void> startRecording() async {
    if (state.isBusy) return;
    await stopSpeaking();
    state = state.copyWith(issue: () => null, failure: () => null);
    await _capture.start();
  }

  /// Stops recording; the take is transcribed and sent automatically.
  Future<void> stopRecording() => _capture.stop();

  Future<void> cancelRecording() => _capture.cancel();

  void dismissProblem() {
    _capture.dismissIssue();
    state = state.copyWith(issue: () => null, failure: () => null);
  }

  void _syncCapture() {
    final capture = _capture.state;
    final phase = switch (capture.phase) {
      CapturePhase.idle => CoachVoicePhase.idle,
      CapturePhase.requesting => CoachVoicePhase.requesting,
      CapturePhase.recording => CoachVoicePhase.recording,
      CapturePhase.finishing => CoachVoicePhase.transcribing,
    };
    final issue = switch (capture.issue) {
      null => null,
      CaptureIssue.denied => CoachVoiceIssue.micDenied,
      CaptureIssue.blocked => CoachVoiceIssue.micBlocked,
      CaptureIssue.unsupported => CoachVoiceIssue.micUnsupported,
      CaptureIssue.startFailed ||
      CaptureIssue.captureFailed => CoachVoiceIssue.micFailed,
      CaptureIssue.tooShort => CoachVoiceIssue.tooShort,
    };
    state = state.copyWith(
      phase: phase,
      elapsed: capture.elapsed,
      issue: issue == null ? null : () => issue,
    );
  }

  Future<void> _onTake(RecordedTake take) async {
    try {
      final voice = await ref.read(coachVoiceRepositoryProvider.future);
      final learner = await ref.read(learnerContextLoaderProvider)();
      if (!ref.mounted) return;
      final text = await voice.transcribe(
        take.wav,
        locale: config.locale,
        profile: learner.profile,
        journey: learner.journey,
      );
      if (!ref.mounted) return;
      await ref
          .read(chatControllerProvider(config).notifier)
          .send(text, viaVoice: true);
    } on CoachException catch (failure) {
      if (ref.mounted) state = state.copyWith(failure: () => failure);
    } on Exception catch (error) {
      if (ref.mounted) {
        state = state.copyWith(failure: () => CoachNetworkException(error));
      }
    }
  }

  void _onChat(ChatState? before, ChatState after) {
    if (before == null) return;
    if (after.entries.length < before.entries.length) {
      unawaited(stopSpeaking());
      return;
    }
    if (after.entries.length != before.entries.length + 1) return;
    final entries = after.entries;
    final last = entries.last;
    if (last.role != CoachRole.partner ||
        last.source != CoachSource.grok ||
        entries.length < 2 ||
        !entries[entries.length - 2].viaVoice ||
        !ref.read(coachRepliesAloudProvider)) {
      return;
    }
    unawaited(speak(last.text));
  }

  /// Reads [text] aloud, replacing anything already playing.
  Future<void> speak(String text) async {
    await stopSpeaking();
    if (!ref.mounted) return;
    final run = ++_speechRun;
    state = state.copyWith(
      speech: CoachSpeechPhase.loading,
      speechText: () => text,
      failure: () => null,
    );
    try {
      final voice = await ref.read(coachVoiceRepositoryProvider.future);
      final learner = await ref.read(learnerContextLoaderProvider)();
      if (!ref.mounted || run != _speechRun) return;
      final audio = await voice.speak(
        text,
        locale: config.locale,
        profile: learner.profile,
        journey: learner.journey,
      );
      if (!ref.mounted || run != _speechRun) return;
      if (!_focus.acquire(this, () => unawaited(stopSpeaking()))) {
        _resetSpeech();
        return;
      }
      final clip = await _clips.create(audio, mimeType: 'audio/mpeg');
      if (!ref.mounted || run != _speechRun) {
        await _clips.release(clip);
        return;
      }
      _clip = clip;
      final player = _player = ref.read(takePlayerFactoryProvider)();
      _snapshots = player.snapshots.listen((snapshot) {
        if (run != _speechRun) return;
        if (snapshot.completed) unawaited(stopSpeaking());
      });
      await player.open(clip);
      if (!ref.mounted || run != _speechRun) return;
      state = state.copyWith(speech: CoachSpeechPhase.playing);
      await player.play();
    } on CoachException catch (failure) {
      await _failSpeech(run, failure);
    } on Exception catch (error) {
      await _failSpeech(run, CoachNetworkException(error));
    }
  }

  Future<void> _failSpeech(int run, CoachException failure) async {
    if (!ref.mounted || run != _speechRun) return;
    await stopSpeaking();
    if (ref.mounted) state = state.copyWith(failure: () => failure);
  }

  Future<void> stopSpeaking() {
    _speechRun++;
    _focus.release(this);
    final release = _detachPlayer();
    if (ref.mounted) _resetSpeech();
    return release();
  }

  void _resetSpeech() {
    state = state.copyWith(
      speech: CoachSpeechPhase.idle,
      speechText: () => null,
    );
  }

  /// Forgets the current player and clip now; the returned function stops and
  /// frees them.
  Future<void> Function() _detachPlayer() {
    final player = _player;
    final subscription = _snapshots;
    final clip = _clip;
    _player = null;
    _snapshots = null;
    _clip = null;
    return () async {
      await subscription?.cancel();
      try {
        await player?.pause();
        await player?.dispose();
      } on Exception {
        // The player is being discarded; nothing else to report.
      }
      if (clip != null) {
        try {
          await _clips.release(clip);
        } on Exception {
          // A leftover cache file is harmless.
        }
      }
    };
  }
}
