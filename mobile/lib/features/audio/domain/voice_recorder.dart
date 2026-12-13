import 'dart:typed_data';

import 'level_meter.dart';

/// Outcome of asking for the microphone.
enum MicAccess {
  granted,

  /// Refused this time; asking again may show the prompt again.
  denied,

  /// Refused for good: only system or browser settings can allow it now.
  blocked,

  /// No usable microphone API here (e.g. an insecure browser context).
  unsupported,
}

/// A finished recording held in memory.
final class RecordedTake {
  const RecordedTake({required this.wav, required this.duration});

  /// A complete 16-bit PCM mono WAV file.
  final Uint8List wav;
  final Duration duration;
}

/// Captures microphone audio. One instance records one take at a time.
abstract interface class VoiceRecorder {
  Future<MicAccess> requestAccess();

  /// Opens the app's system settings; false when the platform has none.
  Future<bool> openSettings();

  /// Starts capturing. [onLevel] receives one frame per 10 ms of audio.
  /// [onInterrupted] fires when the platform pauses or ends capture by itself
  /// (a phone call, a disconnected headset); the audio so far is kept.
  /// With [keepAudio] false, audio is measured and immediately discarded.
  Future<void> start({
    required bool keepAudio,
    required void Function(LevelFrame frame) onLevel,
    required void Function() onInterrupted,
  });

  /// Stops capturing and returns the take, or null without kept audio.
  Future<RecordedTake?> stop();

  /// Stops capturing and discards the audio.
  Future<void> cancel();

  Future<void> dispose();
}
