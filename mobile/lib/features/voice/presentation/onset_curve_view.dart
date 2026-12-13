import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/audio/domain/level_meter.dart';

import '../domain/onset_analyzer.dart';

/// Live loudness curve of one attempt with the "gentle ramp" target band.
///
/// The band appears once voicing is detected: it starts at the onset and
/// spans the ramps that rise to the current peak between one and three times
/// the soft-rise threshold. A curve that climbs inside the band is a soft
/// onset; one that shoots up left of it is abrupt.
class OnsetCurveView extends StatelessWidget {
  const OnsetCurveView({
    super.key,
    required this.analyzer,
    required this.repaint,
    this.height = 140,
  });

  final OnsetAnalyzer analyzer;

  /// Notifies whenever [analyzer] received frames.
  final Listenable repaint;
  final double height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(context.tokens.radiusMd),
      child: DecoratedBox(
        decoration: const BoxDecoration(color: SozPalette.space),
        child: CustomPaint(
          size: Size.fromHeight(height),
          painter: _CurvePainter(analyzer, repaint),
        ),
      ),
    ),
  );
}

class _CurvePainter extends CustomPainter {
  _CurvePainter(this.analyzer, Listenable repaint) : super(repaint: repaint);

  final OnsetAnalyzer analyzer;

  static const _visibleFrames = 400;

  @override
  void paint(Canvas canvas, Size size) {
    final thresholds = analyzer.thresholds;
    final levels = analyzer.levels;
    final frameMs = thresholds.frame.inMilliseconds;
    final dx = size.width / _visibleFrames;
    final first = levels.length > _visibleFrames
        ? levels.length - _visibleFrames
        : 0;
    double y(double db) => size.height * (1 - meterFraction(db));

    final grid = Paint()
      ..color = Colors.white12
      ..strokeWidth = 1;
    for (final db in [-45.0, -30.0, -15.0]) {
      canvas.drawLine(Offset(0, y(db)), Offset(size.width, y(db)), grid);
    }

    final onset = analyzer.onsetIndex;
    if (onset != null && onset >= first && levels.length > onset) {
      _band(canvas, size, levels, onset, first, dx, frameMs, y);
    }

    if (levels.length < 2) return;
    final line = Path();
    final area = Path();
    for (var i = first; i < levels.length; i++) {
      final point = Offset((i - first) * dx, y(levels[i]));
      if (i == first) {
        line.moveTo(point.dx, point.dy);
        area.moveTo(point.dx, size.height);
        area.lineTo(point.dx, point.dy);
      } else {
        line.lineTo(point.dx, point.dy);
        area.lineTo(point.dx, point.dy);
      }
    }
    area
      ..lineTo((levels.length - 1 - first) * dx, size.height)
      ..close();
    canvas
      ..drawPath(
        area,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x661FCB97), Color(0x001FCB97)],
          ).createShader(Offset.zero & size),
      )
      ..drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = SozPalette.mint,
      );
  }

  void _band(
    Canvas canvas,
    Size size,
    List<double> levels,
    int onset,
    int first,
    double dx,
    int frameMs,
    double Function(double) y,
  ) {
    var peak = silenceDb;
    for (var i = onset; i < levels.length; i++) {
      if (levels[i] > peak) peak = levels[i];
    }
    final x0 = (onset - first) * dx;
    final rise = analyzer.thresholds.riseFor(analyzer.mode).inMilliseconds;
    final soonX = x0 + rise / frameMs * dx;
    final lateX = x0 + 3 * rise / frameMs * dx;
    final base = y(analyzer.noiseFloorDb);
    final top = y(peak);
    final band = Path()
      ..moveTo(x0, base)
      ..lineTo(soonX, top)
      ..lineTo(lateX.clamp(0, size.width), top)
      ..close();
    canvas
      ..drawPath(band, Paint()..color = const Color(0x3314B8A6))
      ..drawPath(
        band,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = SozPalette.teal,
      );
  }

  @override
  bool shouldRepaint(_CurvePainter old) => old.analyzer != analyzer;
}
