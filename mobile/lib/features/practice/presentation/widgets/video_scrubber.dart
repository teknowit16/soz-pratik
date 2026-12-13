import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

import '../../domain/video_timeline.dart';
import '../video_labels.dart';

/// Seekable timeline with a tick at every segment boundary. Works with touch,
/// mouse, keyboard (arrows jump a segment, Home/End jump to the ends) and
/// screen-reader increase/decrease actions.
class VideoScrubber extends StatelessWidget {
  const VideoScrubber({
    super.key,
    required this.controller,
    required this.color,
  });

  final VideoPlaybackController controller;
  final Color color;

  void _seekFraction(double fraction) {
    final total = controller.timeline.total;
    controller.seek(total * fraction.clamp(0.0, 1.0));
  }

  void _step(int direction) {
    final index = controller.segmentIndex;
    final timeline = controller.timeline;
    if (direction > 0) {
      controller.seekToSegment(index + 1);
      if (index + 1 >= timeline.length) controller.seek(timeline.total);
    } else {
      final atStart =
          controller.position - timeline.startOf(index) <
          const Duration(milliseconds: 600);
      controller.seekToSegment(atStart ? index - 1 : index);
      if (atStart && index == 0) controller.seek(Duration.zero);
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.arrowUp) {
      _step(1);
    } else if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowDown) {
      _step(-1);
    } else if (key == LogicalKeyboardKey.home) {
      controller.seek(Duration.zero);
    } else if (key == LogicalKeyboardKey.end) {
      controller.seek(controller.timeline.total);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final timeline = controller.timeline;
    final position = controller.position;
    return Focus(
      onKeyEvent: _onKey,
      child: Builder(
        builder: (context) {
          final focused = Focus.of(context).hasFocus;
          return Semantics(
            slider: true,
            label: l10n.practiceVideoTimeline,
            value: l10n.practiceVideoTimePosition(
              formatClock(position),
              formatClock(timeline.total),
            ),
            increasedValue: l10n.practiceVideoNextSegment,
            decreasedValue: l10n.practiceVideoPreviousSegment,
            onIncrease: () => _step(1),
            onDecrease: () => _step(-1),
            child: ExcludeSemantics(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  void seekAt(double dx) =>
                      _seekFraction((dx - 12) / (width - 24));
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (d) {
                      Focus.of(context).requestFocus();
                      seekAt(d.localPosition.dx);
                    },
                    onHorizontalDragStart: (d) => seekAt(d.localPosition.dx),
                    onHorizontalDragUpdate: (d) => seekAt(d.localPosition.dx),
                    child: SizedBox(
                      height: 48,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _ScrubberPainter(
                          progress: controller.progress,
                          ticks: timeline.tickFractions,
                          color: color,
                          focused: focused,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ScrubberPainter extends CustomPainter {
  const _ScrubberPainter({
    required this.progress,
    required this.ticks,
    required this.color,
    required this.focused,
  });

  final double progress;
  final List<double> ticks;
  final Color color;
  final bool focused;

  static const _inset = 12.0;
  static const _barHeight = 10.0;

  @override
  void paint(Canvas canvas, Size size) {
    final left = _inset;
    final width = size.width - _inset * 2;
    final y = size.height / 2;
    final track = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, y - _barHeight / 2, width, _barHeight),
      const Radius.circular(_barHeight),
    );
    canvas.drawRRect(track, Paint()..color = SozPalette.violetSoft);
    canvas.save();
    canvas.clipRRect(track);
    canvas.drawRect(
      Rect.fromLTWH(left, y - _barHeight / 2, width * progress, _barHeight),
      Paint()..color = color,
    );
    final tick = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.5;
    for (final fraction in ticks) {
      final x = left + width * fraction;
      canvas.drawLine(
        Offset(x, y - _barHeight / 2),
        Offset(x, y + _barHeight / 2),
        tick,
      );
    }
    canvas.restore();
    final thumb = Offset(left + width * progress, y);
    if (focused) {
      canvas.drawCircle(
        thumb,
        17,
        Paint()..color = color.withValues(alpha: 0.28),
      );
    }
    canvas.drawCircle(thumb, 11, Paint()..color = Colors.white);
    canvas.drawCircle(
      thumb,
      11,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_ScrubberPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.focused != focused ||
      old.ticks != ticks;
}
