import 'package:flutter/scheduler.dart';

import '../../domain/timed_controller.dart';

/// Feeds frame time to a [TimedController] while it is playing and idles
/// (no frames requested) while it is not. A single long frame, for example
/// after the tab was in the background, is capped so timing never jumps.
final class PlaybackDriver {
  PlaybackDriver({
    required TickerProvider vsync,
    required this.controller,
    this.maxStep = const Duration(milliseconds: 250),
  }) {
    _ticker = vsync.createTicker(_onTick);
    controller.addListener(_sync);
    _sync();
  }

  final TimedController controller;
  final Duration maxStep;
  late final Ticker _ticker;
  Duration _last = Duration.zero;

  void _sync() {
    if (controller.isPlaying && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!controller.isPlaying && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _onTick(Duration elapsed) {
    final delta = elapsed - _last;
    _last = elapsed;
    controller.advance(delta > maxStep ? maxStep : delta);
  }

  void dispose() {
    controller.removeListener(_sync);
    _ticker.dispose();
  }
}
