import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/take_player.dart';
import '../domain/take_store.dart';
import 'audio_focus.dart';

enum PlaybackPhase { idle, loading, playing, paused, missing, failed }

/// Plays one stored take with app-wide [AudioFocus]: starting it pauses
/// any other player and stops any recording, and losing focus pauses it.
/// The player is created on first play and released on [dispose].
class TakePlayback extends ChangeNotifier {
  TakePlayback({
    required this._store,
    required this._takeId,
    required this._createPlayer,
    required this._focus,
    this._duration,
  });

  final TakeStore _store;
  final String _takeId;
  final TakePlayer Function() _createPlayer;
  final AudioFocus _focus;

  TakePlayer? _player;
  StreamSubscription<PlayerSnapshot>? _snapshots;
  bool _opened = false;
  bool _disposed = false;
  PlaybackPhase _phase = PlaybackPhase.idle;
  Duration _position = Duration.zero;
  Duration? _duration;

  PlaybackPhase get phase => _phase;
  Duration get position => _position;
  Duration? get duration => _duration;
  bool get isPlaying => _phase == PlaybackPhase.playing;

  /// Fraction of the take already played, 0–1.
  double get progress {
    final total = _duration;
    if (total == null || total <= Duration.zero) return 0;
    return (_position.inMicroseconds / total.inMicroseconds).clamp(0.0, 1.0);
  }

  Future<void> toggle() => isPlaying ? pause() : play();

  Future<void> play() async {
    if (_disposed ||
        _phase == PlaybackPhase.loading ||
        _phase == PlaybackPhase.playing) {
      return;
    }
    if (!_focus.acquire(this, _focusLost)) return;
    try {
      final player = _player ??= _attach(_createPlayer());
      if (!_opened) {
        _update(PlaybackPhase.loading);
        final uri = await _store.playbackUri(_takeId);
        if (_disposed) return;
        final duration = await player.open(uri);
        if (_disposed) return;
        _opened = true;
        if (duration != null && duration > Duration.zero) _duration = duration;
      }
      if (!_focus.isHeldBy(this)) {
        _update(PlaybackPhase.paused);
        return;
      }
      await player.play();
      if (!_disposed && _phase != PlaybackPhase.idle) {
        _update(PlaybackPhase.playing);
      }
    } on TakeNotFoundException {
      _focus.release(this);
      _update(PlaybackPhase.missing);
    } catch (_) {
      _focus.release(this);
      _update(PlaybackPhase.failed);
    }
  }

  Future<void> pause() async {
    if (_disposed || _phase != PlaybackPhase.playing) return;
    _focus.release(this);
    _update(PlaybackPhase.paused);
    try {
      await _player?.pause();
    } catch (_) {
      _update(PlaybackPhase.failed);
    }
  }

  void _focusLost() => unawaited(pause());

  TakePlayer _attach(TakePlayer player) {
    _snapshots = player.snapshots.listen((snapshot) {
      if (_disposed) return;
      if (snapshot.completed) {
        _focus.release(this);
        _position = Duration.zero;
        _update(PlaybackPhase.idle);
        unawaited(_rewind());
        return;
      }
      _position = snapshot.position;
      if (_phase == PlaybackPhase.playing || _phase == PlaybackPhase.paused) {
        _update(
          snapshot.playing ? PlaybackPhase.playing : PlaybackPhase.paused,
        );
      } else {
        notifyListeners();
      }
    });
    return player;
  }

  Future<void> _rewind() async {
    try {
      await _player?.pause();
      await _player?.seek(Duration.zero);
    } catch (_) {
      // Rewinding is a convenience; the next play reopens if it failed.
      _opened = false;
    }
  }

  void _update(PlaybackPhase phase) {
    if (_disposed) return;
    _phase = phase;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _focus.release(this);
    final player = _player;
    final snapshots = _snapshots;
    _player = null;
    _snapshots = null;
    unawaited(() async {
      try {
        await snapshots?.cancel();
        await player?.dispose();
      } catch (_) {
        // The owner is gone; nothing remains to report a disposal error to.
      }
    }());
    super.dispose();
  }
}
