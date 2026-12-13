import '../domain/speech_clips.dart';
import '../domain/take_store.dart';

/// Platforms without files or a browser keep takes in memory.
TakeStore createTakeStore({required bool drafts}) => MemoryTakeStore();

/// Whether this platform exposes a microphone API at all.
Future<bool> microphoneApiAvailable() async => false;

SpeechClips createSpeechClips() => const DataSpeechClips();
