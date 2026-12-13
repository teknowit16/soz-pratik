import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

/// Decorative planet with a rocket that flies in along its orbit once per
/// step. Plays a single entrance (never loops) and is static with reduced
/// motion.
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({
    super.key,
    required this.palette,
    required this.icon,
    this.height = 156,
  });

  final PlanetPalette palette;
  final IconData icon;
  final double height;

  static const _startAngle = math.pi * 0.95;
  static const _endAngle = math.pi * 1.78;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: tokens.motion(context, tokens.motionSlow),
          curve: Curves.easeOutCubic,
          builder: (context, t, _) => LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(constraints.maxWidth, height);
              final center = size.center(Offset.zero);
              final orbit = Size(height * 1.25, height * 0.62);
              final angle = _startAngle + (_endAngle - _startAngle) * t;
              final rocket =
                  center +
                  Offset(
                    math.cos(angle) * orbit.width / 2,
                    math.sin(angle) * orbit.height / 2,
                  );
              final planet = height * (0.46 + 0.06 * t);
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _OrbitPainter(
                        palette: palette,
                        progress: t,
                        orbit: orbit,
                      ),
                    ),
                  ),
                  Positioned(
                    left: center.dx - planet / 2,
                    top: center.dy - planet / 2,
                    width: planet,
                    height: planet,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: palette.gradient,
                        boxShadow: [
                          BoxShadow(
                            color: palette.base.withValues(alpha: 0.35),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Icon(
                        icon,
                        color: Colors.white,
                        size: planet * 0.42,
                      ),
                    ),
                  ),
                  Positioned(
                    left: rocket.dx - 18,
                    top: rocket.dy - 18,
                    child: Transform.rotate(
                      angle: angle + math.pi / 4,
                      child: const Icon(
                        Icons.rocket_rounded,
                        size: 36,
                        color: SozPalette.violetDark,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  const _OrbitPainter({
    required this.palette,
    required this.progress,
    required this.orbit,
  });

  final PlanetPalette palette;
  final double progress;
  final Size orbit;

  static const _stars = [
    Offset(0.12, 0.2),
    Offset(0.86, 0.16),
    Offset(0.78, 0.82),
    Offset(0.2, 0.78),
    Offset(0.93, 0.5),
    Offset(0.05, 0.52),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final orbitRect = Rect.fromCenter(
      center: center,
      width: orbit.width,
      height: orbit.height,
    );
    canvas.drawOval(
      orbitRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = palette.base.withValues(alpha: 0.35),
    );
    final glow = Paint()
      ..color = palette.light.withValues(alpha: 0.35 * progress);
    canvas.drawCircle(center, size.height * 0.42, glow);
    for (final (index, star) in _stars.indexed) {
      final appear = ((progress * _stars.length) - index).clamp(0.0, 1.0);
      if (appear == 0) continue;
      canvas.drawCircle(
        Offset(star.dx * size.width, star.dy * size.height),
        2.5 + (index % 3),
        Paint()..color = SozPalette.sun.withValues(alpha: appear),
      );
    }
  }

  @override
  bool shouldRepaint(_OrbitPainter old) =>
      old.progress != progress || old.palette != palette || old.orbit != orbit;
}
