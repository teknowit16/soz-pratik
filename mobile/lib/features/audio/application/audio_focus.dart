import 'package:flutter/foundation.dart';

/// Lets one recorder or player use audio at a time across the whole app.
///
/// Acquiring focus takes it from the current holder, whose `onLost`
/// callback must stop recording or pause playback. While the app is hidden
/// focus is [suspended]: nobody can acquire it, so a permission prompt that
/// resolves in the background cannot open the microphone.
final class AudioFocus {
  Object? _owner;
  VoidCallback? _onLost;
  bool _suspended = false;

  bool get suspended => _suspended;

  bool isHeldBy(Object owner) => identical(_owner, owner);

  /// Takes focus for [owner]; false while the app is hidden.
  bool acquire(Object owner, VoidCallback onLost) {
    if (_suspended) return false;
    if (identical(_owner, owner)) {
      _onLost = onLost;
      return true;
    }
    final previous = _onLost;
    _owner = owner;
    _onLost = onLost;
    previous?.call();
    return true;
  }

  void release(Object owner) {
    if (!identical(_owner, owner)) return;
    _owner = null;
    _onLost = null;
  }

  /// The app went to the background: stop whoever holds focus.
  void suspend() {
    _suspended = true;
    final previous = _onLost;
    _owner = null;
    _onLost = null;
    previous?.call();
  }

  void resume() => _suspended = false;
}
