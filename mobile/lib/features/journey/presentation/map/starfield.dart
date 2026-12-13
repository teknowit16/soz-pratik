import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

@immutable
class _StarLayer {
  const _StarLayer({
    required this.points,
    required this.size,
    required this.color,
    required this.rate,
  });

  /// Positions as shares of the canvas, so the field scales to any size.
  final List<Offset> points;
  final double size;
  final Color color;

  /// How much of the scroll distance this layer follows; deeper = slower.
  final double rate;
}

/// Deep-space backdrop: gradient, two soft nebulae and three star layers that
/// drift at different speeds as the map scrolls (parallax). Deterministic, so
/// the sky never reshuffles between rebuilds or runs.
final class StarfieldPainter extends CustomPainter {
  StarfieldPainter({required this.scroll, required this.parallax})
    : super(repaint: parallax ? scroll : null);

  final ScrollController scroll;

  /// Off when the platform asks to reduce motion.
  final bool parallax;

  static final List<_StarLayer> _layers = _generate();

  static List<_StarLayer> _generate() {
    final random = math.Random(0x50A2);
    List<Offset> scatter(int count) => [
      for (var i = 0; i < count; i++)
        Offset(random.nextDouble(), random.nextDouble()),
    ];
    return [
      _StarLayer(
        points: scatter(64),
        size: 1.3,
        color: const Color(0x73FFFFFF),
        rate: 0.05,
      ),
      _StarLayer(
        points: scatter(38),
        size: 2,
        color: const Color(0xB3DCE6FF),
        rate: 0.12,
      ),
      _StarLayer(
        points: scatter(14),
        size: 3,
        color: const Color(0xE6FFE9A8),
        rate: 0.24,
      ),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = ui.Gradient.linear(
          bounds.topCenter,
          bounds.bottomCenter,
          const [SozPalette.spaceDeep, Color(0xFF1B1550), Color(0xFF241866)],
          const [0, 0.55, 1],
        ),
    );
    final offset = parallax && scroll.hasClients ? scroll.offset : 0.0;
    _nebula(
      canvas,
      Offset(size.width * 0.85, size.height * 0.18 - offset * 0.03),
      size.shortestSide * 0.7,
      const Color(0x336C4CF5),
    );
    _nebula(
      canvas,
      Offset(size.width * 0.1, size.height * 0.78 - offset * 0.05),
      size.shortestSide * 0.8,
      const Color(0x2614B8A6),
    );

    for (final layer in _layers) {
      final shift = offset * layer.rate;
      final positions = [
        for (final p in layer.points)
          Offset(p.dx * size.width, (p.dy * size.height - shift) % size.height),
      ];
      canvas.drawPoints(
        ui.PointMode.points,
        positions,
        Paint()
          ..color = layer.color
          ..strokeWidth = layer.size
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _nebula(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(center, radius, [
          color,
          color.withValues(alpha: 0),
        ]),
    );
  }

  @override
  bool shouldRepaint(StarfieldPainter old) =>
      old.scroll != scroll || old.parallax != parallax;
}
