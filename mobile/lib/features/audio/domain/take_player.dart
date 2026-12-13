import 'package:flutter/foundation.dart';

/// What an audio player is doing, as one immutable snapshot.
@immutable
final class PlayerSnapshot {
  const PlayerSnapshot({
    this.playing = false,
    this.completed = false,
    this.position = Duration.zero,
  });

  final bool playing;
  final bool completed;
  final Duration position;

  @override
  bool operator ==(Object other) =>
      other is PlayerSnapshot &&
      other.playing == playing &&
      other.completed == completed &&
      other.position == position;

  @override
  int get hashCode => Object.hash(playing, completed, position);
}

/// Plays one audio URI at a time.
abstract interface class TakePlayer {
  Stream<PlayerSnapshot> get snapshots;

  /// Opens [uri] and returns its duration when known.
  Future<Duration?> open(Uri uri);

  /// Starts playback; completes once playback has started.
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position);
  Future<void> dispose();
}
