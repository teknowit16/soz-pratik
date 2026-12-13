import 'dart:async';

import 'package:just_audio/just_audio.dart';

import '../domain/take_player.dart';

/// [TakePlayer] over just_audio; `file:` and `blob:` URIs both play.
final class JustAudioTakePlayer implements TakePlayer {
  JustAudioTakePlayer() {
    _subscriptions
      ..add(_player.playerStateStream.listen((_) => _emit()))
      ..add(
        _player
            .createPositionStream(
              minPeriod: const Duration(milliseconds: 100),
              maxPeriod: const Duration(milliseconds: 250),
            )
            .listen((_) => _emit()),
      );
  }

  final _player = AudioPlayer();
  final _snapshots = StreamController<PlayerSnapshot>.broadcast();
  final _subscriptions = <StreamSubscription<Object?>>[];

  @override
  Stream<PlayerSnapshot> get snapshots => _snapshots.stream;

  @override
  Future<Duration?> open(Uri uri) =>
      _player.setAudioSource(AudioSource.uri(uri), preload: true);

  @override
  Future<void> play() async {
    if (_player.processingState == ProcessingState.completed) {
      await _player.seek(Duration.zero);
    }
    // just_audio's play() completes only when playback stops again.
    unawaited(_player.play().catchError((Object _) => _emit()));
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _snapshots.close();
    await _player.dispose();
  }

  void _emit() {
    if (_snapshots.isClosed) return;
    final state = _player.playerState;
    final completed = state.processingState == ProcessingState.completed;
    _snapshots.add(
      PlayerSnapshot(
        playing: state.playing && !completed,
        completed: completed,
        position: _player.position,
      ),
    );
  }
}
