import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

import '../../domain/journey_models.dart';

/// Number of distinct surface variants per style; a level's number picks one
/// so neighbouring planets of the same style do not look identical.
const int planetVariants = 4;

/// Colours a planet is painted with, optionally drained for locked levels.
@immutable
final class PlanetColors {
  const PlanetColors({
    required this.light,
    required this.base,
    required this.dark,
  });

  factory PlanetColors.of(PlanetPalette palette, {required bool locked}) {
    if (!locked) {
      return PlanetColors(
        light: palette.light,
        base: palette.base,
        dark: palette.dark,
      );
    }
    Color drain(Color color, double lightness) {
      final hsl = HSLColor.fromColor(color);
      return hsl
          .withSaturation(0.07)
          .withLightness((hsl.lightness * lightness).clamp(0.0, 1.0))
          .toColor();
    }

    return PlanetColors(
      light: drain(palette.light, 0.78),
      base: drain(palette.base, 0.72),
      dark: drain(palette.dark, 0.7),
    );
  }

  final Color light;
  final Color base;
  final Color dark;

  @override
  bool operator ==(Object other) =>
      other is PlanetColors &&
      other.light == light &&
      other.base == base &&
      other.dark == dark;

  @override
  int get hashCode => Object.hash(light, base, dark);
}

/// Paints one procedural planet filling the shortest side of its box.
///
/// All geometry is generated once per (style, variant) in unit space — the
/// sphere has radius 1 — and cached, so painting only transforms and fills.
/// Callers wrap the painter in a `RepaintBoundary`; it never animates.
final class PlanetPainter extends CustomPainter {
  const PlanetPainter({
    required this.style,
    required this.palette,
    this.locked = false,
    this.variant = 0,
  });

  final PlanetStyle style;
  final PlanetPalette palette;
  final bool locked;
  final int variant;

  /// Share of the half-box the sphere occupies; ringed planets leave room for
  /// the ring.
  static double sphereFraction(PlanetStyle style) =>
      style == PlanetStyle.ringed ? 0.56 : 0.94;

  static final _shapes = <(PlanetStyle, int), _Shapes>{};

  static _Shapes _shapesFor(PlanetStyle style, int variant) => _shapes
      .putIfAbsent((style, variant), () => _Shapes.generate(style, variant));

  @override
  void paint(Canvas canvas, Size size) {
    final half = size.shortestSide / 2;
    if (half <= 0) return;
    final colors = PlanetColors.of(palette, locked: locked);
    final shapes = _shapesFor(style, variant % planetVariants);

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(half * sphereFraction(style));

    if (style == PlanetStyle.ringed) _paintRing(canvas, colors, front: false);

    final body = Rect.fromCircle(center: Offset.zero, radius: 1);
    final disk = Path()..addOval(body);
    canvas.drawCircle(
      Offset.zero,
      1,
      Paint()..shader = _bodyShader(colors, body),
    );
    canvas.save();
    canvas.clipPath(disk);
    switch (style) {
      case PlanetStyle.rocky:
        _paintCraters(canvas, colors, shapes);
      case PlanetStyle.gas:
        _paintBands(canvas, colors, shapes, storm: true);
      case PlanetStyle.ringed:
        _paintBands(canvas, colors, shapes, storm: false);
      case PlanetStyle.ice:
        _paintFacets(canvas, colors, shapes);
      case PlanetStyle.lava:
        _paintCracks(canvas, colors, shapes);
      case PlanetStyle.ocean:
        _paintContinents(canvas, colors, shapes);
      case PlanetStyle.crystal:
        _paintGem(canvas, colors, shapes);
    }
    _paintShading(canvas, body);
    canvas.restore();

    if (style == PlanetStyle.ringed) _paintRing(canvas, colors, front: true);
    canvas.restore();
  }

  Shader _bodyShader(PlanetColors c, Rect body) {
    final (inner, mid, outer) = switch (style) {
      PlanetStyle.lava => (
        Color.lerp(c.base, _ember, 0.55)!,
        Color.lerp(c.dark, _ember, 0.7)!,
        Color.lerp(c.dark, _ember, 0.9)!,
      ),
      PlanetStyle.ice => (
        Color.lerp(c.light, Colors.white, 0.6)!,
        Color.lerp(c.light, Colors.white, 0.2)!,
        c.base,
      ),
      _ => (c.light, c.base, c.dark),
    };
    return RadialGradient(
      center: const Alignment(-0.42, -0.48),
      radius: 1.12,
      colors: [inner, mid, outer],
      stops: const [0, 0.5, 1],
    ).createShader(body);
  }

  void _paintShading(Canvas canvas, Rect body) {
    canvas.drawCircle(
      Offset.zero,
      1,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.38, -0.42),
          radius: 1.3,
          colors: [Color(0x00000000), Color(0x00000000), Color(0x59080520)],
          stops: [0, 0.58, 1],
        ).createShader(body),
    );
    canvas.save();
    canvas.translate(-0.42, -0.5);
    canvas.rotate(-0.7);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 0.62, height: 0.3),
      Paint()..color = Colors.white.withValues(alpha: locked ? 0.16 : 0.3),
    );
    canvas.restore();
  }

  void _paintCraters(Canvas canvas, PlanetColors c, _Shapes s) {
    final fill = Paint()..color = c.dark.withValues(alpha: 0.42);
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.035
      ..color = c.light.withValues(alpha: 0.55);
    for (final crater in s.craters) {
      canvas.drawCircle(crater.center, crater.radius, fill);
      canvas.drawArc(
        Rect.fromCircle(
          center: crater.center + Offset(0.02, 0.02) * crater.radius * 4,
          radius: crater.radius,
        ),
        math.pi * 0.15,
        math.pi * 0.8,
        false,
        rim,
      );
    }
  }

  void _paintBands(
    Canvas canvas,
    PlanetColors c,
    _Shapes s, {
    required bool storm,
  }) {
    for (final (index, band) in s.bands.indexed) {
      canvas.drawPath(
        band,
        Paint()
          ..color = Color.lerp(
            c.base,
            index.isEven ? c.dark : c.light,
            storm ? 0.4 : 0.28,
          )!,
      );
    }
    if (storm) {
      canvas.drawOval(
        Rect.fromCenter(center: s.storm, width: 0.5, height: 0.26),
        Paint()..color = c.dark.withValues(alpha: 0.6),
      );
      canvas.drawOval(
        Rect.fromCenter(center: s.storm, width: 0.3, height: 0.13),
        Paint()..color = c.light.withValues(alpha: 0.65),
      );
    }
  }

  void _paintFacets(Canvas canvas, PlanetColors c, _Shapes s) {
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.02
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.white.withValues(alpha: 0.55);
    for (final (index, facet) in s.facets.indexed) {
      canvas.drawPath(
        facet,
        Paint()
          ..color = (index.isEven ? Colors.white : c.dark).withValues(
            alpha: index.isEven ? 0.22 : 0.16,
          ),
      );
      canvas.drawPath(facet, edge);
    }
  }

  void _paintCracks(Canvas canvas, PlanetColors c, _Shapes s) {
    final glow = Color.lerp(const Color(0xFFFF7A1A), c.light, 0.25)!;
    final core = Color.lerp(const Color(0xFFFFE08A), Colors.white, 0.35)!;
    for (final (width, color) in [
      (0.17, glow.withValues(alpha: 0.28)),
      (0.08, glow.withValues(alpha: 0.7)),
      (0.032, core),
    ]) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = width
        ..color = locked ? color.withValues(alpha: color.a * 0.5) : color;
      for (final crack in s.cracks) {
        canvas.drawPath(crack, paint);
      }
    }
  }

  void _paintContinents(Canvas canvas, PlanetColors c, _Shapes s) {
    final land = Color.lerp(
      const Color(0xFF8BD05A),
      c.light,
      locked ? 0.7 : 0.12,
    )!;
    for (final continent in s.continents) {
      canvas.drawPath(
        continent,
        Paint()..color = Color.lerp(land, c.dark, 0.3)!,
      );
      canvas.save();
      canvas.translate(-0.025, -0.03);
      canvas.drawPath(continent, Paint()..color = land);
      canvas.restore();
    }
    final cloud = Paint()..color = Colors.white.withValues(alpha: 0.6);
    for (final rect in s.clouds) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(rect.height / 2)),
        cloud,
      );
    }
  }

  void _paintGem(Canvas canvas, PlanetColors c, _Shapes s) {
    for (final (index, facet) in s.gem.indexed) {
      final t = (index % 4) / 3;
      canvas.drawPath(
        facet,
        Paint()..color = Color.lerp(c.light, c.dark, t * 0.85)!,
      );
    }
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.022
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.white.withValues(alpha: 0.6);
    for (final facet in s.gem) {
      canvas.drawPath(facet, edge);
    }
    canvas.drawPath(
      s.sparkle,
      Paint()..color = Colors.white.withValues(alpha: locked ? 0.5 : 0.95),
    );
  }

  void _paintRing(Canvas canvas, PlanetColors c, {required bool front}) {
    canvas.save();
    canvas.rotate(-0.38);
    final tints = [
      (1.0, 0.13, Color.lerp(c.light, Colors.white, 0.25)!, 0.9),
      (0.87, 0.06, c.dark, 0.7),
      (0.76, 0.1, c.light, 0.85),
    ];
    for (final (scale, width, color, alpha) in tints) {
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: 3.5 * scale,
        height: 0.95 * scale,
      );
      canvas.drawArc(
        rect,
        front ? 0 : math.pi,
        math.pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.butt
          ..color = color.withValues(alpha: alpha),
      );
    }
    canvas.restore();
  }

  static const _ember = Color(0xFF241020);

  @override
  bool shouldRepaint(PlanetPainter old) =>
      old.style != style ||
      old.palette != palette ||
      old.locked != locked ||
      old.variant != variant;
}

@immutable
class _Crater {
  const _Crater(this.center, this.radius);

  final Offset center;
  final double radius;
}

/// Unit-space geometry for every style; only the parts a style needs are
/// filled in.
final class _Shapes {
  _Shapes._({
    this.craters = const [],
    this.bands = const [],
    this.storm = Offset.zero,
    this.facets = const [],
    this.cracks = const [],
    this.continents = const [],
    this.clouds = const [],
    this.gem = const [],
    Path? sparkle,
  }) : sparkle = sparkle ?? Path();

  final List<_Crater> craters;
  final List<Path> bands;
  final Offset storm;
  final List<Path> facets;
  final List<Path> cracks;
  final List<Path> continents;
  final List<Rect> clouds;
  final List<Path> gem;
  final Path sparkle;

  factory _Shapes.generate(PlanetStyle style, int variant) {
    final random = math.Random(style.index * 97 + variant * 31 + 7);
    return switch (style) {
      PlanetStyle.rocky => _Shapes._(craters: _craters(random)),
      PlanetStyle.gas => _Shapes._(
        bands: _bands(random, 7),
        storm: Offset(
          0.12 + random.nextDouble() * 0.3,
          0.25 + random.nextDouble() * 0.3,
        ),
      ),
      PlanetStyle.ringed => _Shapes._(bands: _bands(random, 4)),
      PlanetStyle.ice => _Shapes._(facets: _facets(random)),
      PlanetStyle.lava => _Shapes._(cracks: _cracks(random)),
      PlanetStyle.ocean => _Shapes._(
        continents: _continents(random),
        clouds: _clouds(random),
      ),
      PlanetStyle.crystal => _Shapes._(gem: _gem(random), sparkle: _sparkle()),
    };
  }

  static Offset _inDisk(math.Random random, double maxRadius) {
    final angle = random.nextDouble() * math.pi * 2;
    final distance = math.sqrt(random.nextDouble()) * maxRadius;
    return Offset(math.cos(angle), math.sin(angle)) * distance;
  }

  static List<_Crater> _craters(math.Random random) {
    final craters = <_Crater>[];
    var attempts = 0;
    while (craters.length < 7 && attempts++ < 80) {
      final radius = 0.09 + random.nextDouble() * 0.15;
      final center = _inDisk(random, 0.82 - radius);
      final overlaps = craters.any(
        (other) =>
            (other.center - center).distance < other.radius + radius + 0.05,
      );
      if (!overlaps) craters.add(_Crater(center, radius));
    }
    return craters;
  }

  static List<Path> _bands(math.Random random, int count) {
    final bands = <Path>[];
    final step = 2.2 / count;
    for (var i = 0; i < count; i++) {
      final top = -1.1 + i * step + (random.nextDouble() - 0.5) * step * 0.3;
      final amp = 0.03 + random.nextDouble() * 0.05;
      final path = Path()..moveTo(-1.2, top);
      const segments = 4;
      for (var s = 0; s < segments; s++) {
        final x0 = -1.2 + 2.4 * s / segments;
        final x1 = -1.2 + 2.4 * (s + 1) / segments;
        path.quadraticBezierTo(
          (x0 + x1) / 2,
          top + (s.isEven ? amp : -amp),
          x1,
          top,
        );
      }
      path
        ..lineTo(1.2, 1.2)
        ..lineTo(-1.2, 1.2)
        ..close();
      bands.add(path);
    }
    return bands;
  }

  static List<Path> _facets(math.Random random) {
    final ring = [
      for (var i = 0; i < 7; i++)
        Offset.fromDirection(
          math.pi * 2 * i / 7 + random.nextDouble() * 0.3,
          0.95 + random.nextDouble() * 0.2,
        ),
    ];
    final hub = Offset(
      (random.nextDouble() - 0.5) * 0.3,
      (random.nextDouble() - 0.5) * 0.3,
    );
    final mid = [for (final p in ring) Offset.lerp(hub, p, 0.55)!];
    return [
      for (var i = 0; i < ring.length; i++) ...[
        Path()
          ..moveTo(hub.dx, hub.dy)
          ..lineTo(mid[i].dx, mid[i].dy)
          ..lineTo(mid[(i + 1) % ring.length].dx, mid[(i + 1) % ring.length].dy)
          ..close(),
        Path()
          ..moveTo(mid[i].dx, mid[i].dy)
          ..lineTo(ring[i].dx, ring[i].dy)
          ..lineTo(
            ring[(i + 1) % ring.length].dx,
            ring[(i + 1) % ring.length].dy,
          )
          ..lineTo(mid[(i + 1) % ring.length].dx, mid[(i + 1) % ring.length].dy)
          ..close(),
      ],
    ];
  }

  static List<Path> _cracks(math.Random random) {
    final cracks = <Path>[];
    for (var i = 0; i < 5; i++) {
      var point = _inDisk(random, 0.35);
      var heading = random.nextDouble() * math.pi * 2;
      final path = Path()..moveTo(point.dx, point.dy);
      for (var step = 0; step < 5; step++) {
        heading += (random.nextDouble() - 0.5) * 1.5;
        point += Offset.fromDirection(
          heading,
          0.22 + random.nextDouble() * 0.12,
        );
        path.lineTo(point.dx, point.dy);
      }
      cracks.add(path);
    }
    return cracks;
  }

  static List<Path> _continents(math.Random random) {
    final continents = <Path>[];
    for (var i = 0; i < 4; i++) {
      final center = _inDisk(random, 0.62);
      final radius = 0.2 + random.nextDouble() * 0.2;
      const points = 8;
      final outline = [
        for (var p = 0; p < points; p++)
          center +
              Offset.fromDirection(
                math.pi * 2 * p / points,
                radius * (0.65 + random.nextDouble() * 0.55),
              ),
      ];
      final path = Path();
      final first = Offset.lerp(outline.last, outline.first, 0.5)!;
      path.moveTo(first.dx, first.dy);
      for (var p = 0; p < points; p++) {
        final next = outline[(p + 1) % points];
        final mid = Offset.lerp(outline[p], next, 0.5)!;
        path.quadraticBezierTo(outline[p].dx, outline[p].dy, mid.dx, mid.dy);
      }
      path.close();
      continents.add(path);
    }
    return continents;
  }

  static List<Rect> _clouds(math.Random random) => [
    for (var i = 0; i < 4; i++)
      Rect.fromCenter(
        center: Offset(-0.6 + random.nextDouble() * 1.2, -0.7 + i * 0.45),
        width: 0.5 + random.nextDouble() * 0.4,
        height: 0.1 + random.nextDouble() * 0.05,
      ),
  ];

  static List<Path> _gem(math.Random random) {
    const sides = 6;
    final turn = random.nextDouble() * 0.4;
    final outer = [
      for (var i = 0; i < sides; i++)
        Offset.fromDirection(math.pi * 2 * i / sides + turn, 1.15),
    ];
    final inner = [
      for (var i = 0; i < sides; i++)
        Offset.fromDirection(math.pi * 2 * (i + 0.5) / sides + turn, 0.55),
    ];
    final facets = <Path>[];
    for (var i = 0; i < sides; i++) {
      final next = (i + 1) % sides;
      facets
        ..add(
          Path()
            ..moveTo(outer[i].dx, outer[i].dy)
            ..lineTo(outer[next].dx, outer[next].dy)
            ..lineTo(inner[i].dx, inner[i].dy)
            ..close(),
        )
        ..add(
          Path()
            ..moveTo(inner[i].dx, inner[i].dy)
            ..lineTo(
              inner[(i + sides - 1) % sides].dx,
              inner[(i + sides - 1) % sides].dy,
            )
            ..lineTo(outer[i].dx, outer[i].dy)
            ..close(),
        )
        ..add(
          Path()
            ..moveTo(0, 0)
            ..lineTo(inner[i].dx, inner[i].dy)
            ..lineTo(
              inner[(i + sides - 1) % sides].dx,
              inner[(i + sides - 1) % sides].dy,
            )
            ..close(),
        );
    }
    return facets;
  }

  static Path _sparkle() {
    const c = Offset(-0.38, -0.42);
    const long = 0.26;
    const short = 0.05;
    return Path()
      ..moveTo(c.dx, c.dy - long)
      ..lineTo(c.dx + short, c.dy - short)
      ..lineTo(c.dx + long, c.dy)
      ..lineTo(c.dx + short, c.dy + short)
      ..lineTo(c.dx, c.dy + long)
      ..lineTo(c.dx - short, c.dy + short)
      ..lineTo(c.dx - long, c.dy)
      ..lineTo(c.dx - short, c.dy - short)
      ..close();
  }
}
