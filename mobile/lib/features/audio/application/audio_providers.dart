import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/just_audio_take_player.dart';
import '../data/platform_audio.dart';
import '../data/record_voice_recorder.dart';
import '../domain/speech_clips.dart';
import '../domain/take_player.dart';
import '../domain/take_store.dart';
import '../domain/voice_recorder.dart';
import 'audio_focus.dart';

/// Saved practice takes: files on devices, tab memory on web.
final takeStoreProvider = Provider<TakeStore>(
  (ref) => createTakeStore(drafts: false),
);

/// Unsaved recordings awaiting a decision (e.g. assessment previews).
final draftTakeStoreProvider = Provider<TakeStore>(
  (ref) => createTakeStore(drafts: true),
);

/// Erases every take and draft on this device, on every platform.
/// Settings › "Delete all local data" calls this.
final deleteAllTakesProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    await ref.read(takeStoreProvider).deleteAll();
    await ref.read(draftTakeStoreProvider).deleteAll();
  };
});

/// Saved takes, newest first, refreshed after every change.
final takeListProvider = StreamProvider.autoDispose<List<TakeInfo>>((
  ref,
) async* {
  final store = ref.watch(takeStoreProvider);
  yield await store.list();
  await for (final _ in store.changes) {
    yield await store.list();
  }
});

/// Where synthesised speech is written so a player can open it.
final speechClipsProvider = Provider<SpeechClips>((ref) => createSpeechClips());

final voiceRecorderFactoryProvider = Provider<VoiceRecorder Function()>(
  (ref) => RecordVoiceRecorder.new,
);

final takePlayerFactoryProvider = Provider<TakePlayer Function()>(
  (ref) => JustAudioTakePlayer.new,
);

/// One recorder or player at a time; everything stops when the app is
/// hidden, so the microphone is never left open in the background.
final audioFocusProvider = Provider<AudioFocus>((ref) {
  final focus = AudioFocus();
  final listener = AppLifecycleListener(
    onStateChange: (state) {
      switch (state) {
        case AppLifecycleState.resumed:
          focus.resume();
        case AppLifecycleState.hidden:
        case AppLifecycleState.paused:
        case AppLifecycleState.detached:
          focus.suspend();
        case AppLifecycleState.inactive:
          // Permission prompts make the app inactive without hiding it.
          break;
      }
    },
  );
  ref.onDispose(listener.dispose);
  return focus;
});
