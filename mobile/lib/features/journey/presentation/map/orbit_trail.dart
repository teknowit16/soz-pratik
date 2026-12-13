import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

/// Dotted orbit path between planets. Segments already travelled glow; the
/// rest stay dim.
final class OrbitTrailPainter extends CustomPainter {
  const OrbitTrailPainter({
    required this.segments,
    required this.lit,
    required this.litColor,
  }) : assert(segments.length == lit.length);

  final List<List<Offset>> segments;
  final List<bool> lit;
  final Color litColor;

  @override
  void paint(Canvas canvas, Size size) {
    final dim = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4
      ..color = Colors.white.withValues(alpha: 0.2);
    final bright = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5.5
      ..color = litColor.withValues(alpha: 0.95);
    final halo = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 10
      ..color = litColor.withValues(alpha: 0.18);
    for (final (index, dots) in segments.indexed) {
      if (lit[index]) {
        canvas.drawPoints(ui.PointMode.points, dots, halo);
        canvas.drawPoints(ui.PointMode.points, dots, bright);
      } else {
        canvas.drawPoints(ui.PointMode.points, dots, dim);
      }
    }
  }

  @override
  bool shouldRepaint(OrbitTrailPainter old) =>
      old.segments != segments || old.lit != lit || old.litColor != litColor;
}

/// Colour used for travelled trail segments.
const Color orbitTrailLit = SozPalette.sun;
