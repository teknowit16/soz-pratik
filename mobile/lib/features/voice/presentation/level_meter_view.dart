import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/audio/audio.dart';

/// Live microphone level as a row of bars, colour-coded green (comfortable),
/// amber (quiet) and red (too loud).
class LevelMeterView extends StatelessWidget {
  const LevelMeterView({
    super.key,
    required this.level,
    this.height = 44,
    this.bars = 24,
    this.label,
  });

  final ValueListenable<double> level;
  final double height;
  final int bars;

  /// Spoken description, e.g. "Recording, 4 seconds". Decorative if null.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final meter = ValueListenableBuilder<double>(
      valueListenable: level,
      builder: (context, db, _) => CustomPaint(
        size: Size.fromHeight(height),
        painter: _BarsPainter(meterFraction(db), bars),
      ),
    );
    return SizedBox(
      height: height,
      child: label == null
          ? ExcludeSemantics(child: meter)
          : Semantics(label: label, liveRegion: false, child: meter),
    );
  }
}

class _BarsPainter extends CustomPainter {
  const _BarsPainter(this.fraction, this.bars);

  final double fraction;
  final int bars;

  @override
  void paint(Canvas canvas, Size size) {
    final slot = size.width / bars;
    final paint = Paint()..strokeCap = StrokeCap.round;
    paint.strokeWidth = slot * 0.5;
    final lit = (fraction * bars).ceil();
    for (var i = 0; i < bars; i++) {
      final position = (i + 1) / bars;
      final shape = 0.35 + 0.65 * (0.5 + 0.5 * _wave(i));
      final barHeight = size.height * shape;
      final on = i < lit;
      paint.color = !on
          ? SozPalette.violetSoft
          : position > 0.92
          ? SozPalette.danger
          : position < 0.25
          ? SozPalette.sun
          : SozPalette.mint;
      final x = slot * (i + 0.5);
      canvas.drawLine(
        Offset(x, (size.height - barHeight) / 2),
        Offset(x, (size.height + barHeight) / 2),
        paint,
      );
    }
  }

  static double _wave(int i) => (i % 5 - 2) / 2;

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.fraction != fraction || old.bars != bars;
}
