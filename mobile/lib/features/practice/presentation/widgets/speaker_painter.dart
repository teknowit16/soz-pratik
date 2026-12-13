import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

import '../../domain/video_pose.dart';

/// Draws the animated speaker of a video lesson from a [VideoPose]: face and
/// mouth shapes, throat and jaw tension, breathing chest and belly, airflow
/// and a sound ribbon. The drawing is in a unit square scaled to the canvas
/// width, so the character looks the same at any size.
class SpeakerPainter extends CustomPainter {
  const SpeakerPainter({
    required this.pose,
    required this.palette,
    required this.clock,
  });

  final VideoPose pose;
  final PlanetPalette palette;

  /// Seconds since the lesson started; drives blinking and particle flow.
  /// Zero gives a still frame (reduce-motion).
  final double clock;

  static const _skin = Color(0xFFF3C6A0);
  static const _skinShade = Color(0xFFE2A97E);
  static const _hair = Color(0xFF3B2A4A);
  static const _lip = Color(0xFFD9667A);
  static const _lipPale = Color(0xFFF0C9C4);
  static const _mouthDark = Color(0xFF5A1A28);
  static const _tongue = Color(0xFFE8788A);
  static const _lung = Color(0xFFFF9DB5);
  static const _ice = Color(0xFFBDE9FF);

  static const _headCenter = Offset(0.5, 0.40);
  static const _headRx = 0.19;
  static const _headRy = 0.215;
  static const _mouthCenter = Offset(0.5, 0.485);

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width;
    canvas.save();
    canvas.scale(unit, unit);
    final clipHeight = size.height / unit;
    _background(canvas, clipHeight);

    final shake = pose.jitter * 0.0045;
    final head = Offset(
      math.sin(clock * 61) * shake,
      -0.012 * pose.breath + math.cos(clock * 47) * shake,
    );
    _torso(canvas, head);
    _neckAndThroat(canvas, head);
    _head(canvas, head);
    _eyes(canvas, head);
    final mouth = _mouth(canvas, head);
    _airflow(canvas, mouth);
    _voice(canvas, mouth);
    _frozen(canvas, head);
    _pauseMark(canvas);
    canvas.restore();
  }

  void _background(Canvas canvas, double height) {
    final rect = Rect.fromLTWH(0, 0, 1, height);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            palette.light.withValues(alpha: 0.55),
            palette.base.withValues(alpha: 0.35),
          ],
        ).createShader(rect),
    );
    final bubble = Paint()..color = Colors.white.withValues(alpha: 0.28);
    canvas.drawCircle(const Offset(0.14, 0.16), 0.07, bubble);
    canvas.drawCircle(const Offset(0.88, 0.3), 0.045, bubble);
    canvas.drawCircle(const Offset(0.08, 0.55), 0.03, bubble);
  }

  void _torso(Canvas canvas, Offset head) {
    final lift = head.dy * 0.4;
    final shirt = Paint()..color = SozPalette.violet;
    final body = RRect.fromRectAndCorners(
      Rect.fromLTRB(0.13, 0.70 + lift, 0.87, 1.12),
      topLeft: const Radius.circular(0.22),
      topRight: const Radius.circular(0.22),
    );
    canvas.drawRRect(body, shirt);
    canvas.drawRRect(
      body.deflate(0.012),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.008
        ..color = Colors.white.withValues(alpha: 0.2),
    );
    final breath = pose.breath.clamp(0.0, 1.0);
    final lungPaint = Paint()..color = _lung.withValues(alpha: 0.55);
    final lungScale = 0.8 + 0.4 * breath;
    for (final side in [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(0.5 + side * 0.105, 0.815 + lift);
      canvas.scale(lungScale, lungScale);
      final lung = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 0.1, height: 0.15),
        const Radius.circular(0.05),
      );
      canvas.drawRRect(lung, lungPaint);
      canvas.restore();
    }
    final bellyRadius = 0.075 + 0.06 * breath;
    final bellyCenter = Offset(0.5, 0.96 + lift);
    canvas.drawCircle(
      bellyCenter,
      bellyRadius,
      Paint()..color = SozPalette.violetSoft.withValues(alpha: 0.35),
    );
    canvas.drawCircle(
      bellyCenter,
      bellyRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.007
        ..color = Colors.white.withValues(alpha: 0.5),
    );
  }

  void _neckAndThroat(Canvas canvas, Offset head) {
    final neck = RRect.fromRectAndRadius(
      Rect.fromLTRB(0.43, 0.56 + head.dy, 0.57, 0.74),
      const Radius.circular(0.04),
    );
    canvas.drawRRect(neck, Paint()..color = _skinShade);
    final tension = pose.tension.clamp(0.0, 1.0);
    if (tension <= 0.04) return;
    final center = Offset(0.5, 0.645 + head.dy);
    canvas.drawCircle(
      center,
      0.09,
      Paint()
        ..shader = RadialGradient(
          colors: [
            SozPalette.danger.withValues(alpha: 0.55 * tension),
            SozPalette.danger.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: 0.09)),
    );
    final zigzag = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.007
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = SozPalette.danger.withValues(alpha: 0.4 + 0.6 * tension);
    for (var i = 0; i < 3; i++) {
      final y = 0.615 + i * 0.03 + head.dy;
      final path = Path()..moveTo(0.455, y);
      for (var s = 1; s <= 4; s++) {
        path.lineTo(0.455 + s * 0.022, y + (s.isOdd ? -0.009 : 0.009));
      }
      canvas.drawPath(path, zigzag);
    }
  }

  void _head(Canvas canvas, Offset head) {
    final center = _headCenter + head;
    final skin = Paint()..color = _skin;
    for (final side in [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: center + Offset(side * (_headRx + 0.005), 0.025),
          width: 0.05,
          height: 0.08,
        ),
        Paint()..color = _skinShade,
      );
    }
    final face = Rect.fromCenter(
      center: center,
      width: _headRx * 2,
      height: _headRy * 2,
    );
    canvas.drawOval(face, skin);
    final hair = Path()
      ..addArc(face.inflate(0.004), math.pi * 1.04, math.pi * 0.92)
      ..quadraticBezierTo(
        center.dx + 0.07,
        center.dy - 0.13,
        center.dx - 0.15,
        center.dy - 0.075,
      )
      ..close();
    canvas.drawPath(hair, Paint()..color = _hair);
    if (pose.tension > 0.35) {
      final clench = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.007
        ..strokeCap = StrokeCap.round
        ..color = SozPalette.danger.withValues(alpha: pose.tension);
      for (final side in [-1.0, 1.0]) {
        for (var i = 0; i < 2; i++) {
          final x = center.dx + side * (0.135 + i * 0.012);
          final y = center.dy + 0.115 + i * 0.016;
          canvas.drawLine(
            Offset(x, y),
            Offset(x - side * 0.03, y + 0.008),
            clench,
          );
        }
      }
    }
    final blush = Paint()
      ..color = SozPalette.pink.withValues(
        alpha: 0.12 + 0.2 * pose.smile.clamp(0.0, 1.0),
      );
    for (final side in [-1.0, 1.0]) {
      canvas.drawCircle(center + Offset(side * 0.115, 0.075), 0.026, blush);
    }
    canvas.drawPath(
      Path()
        ..moveTo(center.dx - 0.008, center.dy + 0.04)
        ..quadraticBezierTo(
          center.dx - 0.022,
          center.dy + 0.075,
          center.dx + 0.004,
          center.dy + 0.073,
        ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.006
        ..strokeCap = StrokeCap.round
        ..color = _skinShade,
    );
  }

  void _eyes(Canvas canvas, Offset head) {
    final center = _headCenter + head;
    final blinkPhase = (clock % 3.4) / 3.4;
    final blinking = clock > 0 && blinkPhase > 0.965 && pose.frozen < 0.5;
    final open = blinking ? 0.12 : 1.0;
    final gaze = pose.gazeX.clamp(-1.0, 1.0) * 0.011;
    for (final side in [-1.0, 1.0]) {
      final eye = center + Offset(side * 0.075, -0.03);
      canvas.drawOval(
        Rect.fromCenter(center: eye, width: 0.075, height: 0.07 * open),
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        eye + Offset(gaze, 0),
        0.017 * (blinking ? 0.5 : 1),
        Paint()..color = SozPalette.space,
      );
      if (!blinking) {
        canvas.drawCircle(
          eye + Offset(gaze + 0.006, -0.006),
          0.005,
          Paint()..color = Colors.white,
        );
      }
      if (pose.eyeContact > 0.02) {
        final ring = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.006
          ..color = palette.dark.withValues(alpha: 0.7 * pose.eyeContact);
        canvas.drawCircle(eye, 0.044 + 0.01 * pose.eyeContact, ring);
        final beam = Path()
          ..moveTo(eye.dx - 0.012, eye.dy + 0.03)
          ..lineTo(0.5 + side * 0.03, 0.97)
          ..lineTo(0.5 - side * 0.03, 0.97)
          ..lineTo(eye.dx + 0.012, eye.dy + 0.03)
          ..close();
        canvas.drawPath(
          beam,
          Paint()
            ..color = palette.base.withValues(alpha: 0.16 * pose.eyeContact),
        );
      }
      final lift = pose.browRaise * 0.018;
      final worry = pose.tension * 0.012;
      final browPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.009
        ..strokeCap = StrokeCap.round
        ..color = _hair;
      final y = eye.dy - 0.05 - lift;
      canvas.drawLine(
        Offset(eye.dx - side * 0.034, y - worry),
        Offset(eye.dx + side * 0.034, y + worry * 0.2),
        browPaint,
      );
    }
  }

  /// Draws the mouth and returns where sound and air leave it.
  Offset _mouth(Canvas canvas, Offset head) {
    final center = _mouthCenter + head;
    final smile = pose.smile.clamp(0.0, 1.0);
    final open = pose.mouthOpen.clamp(0.0, 1.0);
    final contact = pose.lipContact.clamp(0.0, 1.0);
    final pressure = pose.lipPressure.clamp(0.0, 1.0);
    final halfWidth = 0.062 + 0.018 * smile - 0.026 * open * (1 - smile);
    final lift = smile * 0.02 - pose.tension * 0.012;
    final openHeight = 0.095 * open * (1 - contact);
    final lipColor = Color.lerp(_lip, _lipPale, pressure)!;
    final lipPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.009 + 0.006 * contact
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = lipColor;

    final left = Offset(center.dx - halfWidth, center.dy - lift);
    final right = Offset(center.dx + halfWidth, center.dy - lift);
    final mouth = Path()
      ..moveTo(left.dx, left.dy)
      ..cubicTo(
        center.dx - halfWidth * 0.5,
        center.dy - openHeight * 0.4 + lift * 0.4,
        center.dx + halfWidth * 0.5,
        center.dy - openHeight * 0.4 + lift * 0.4,
        right.dx,
        right.dy,
      )
      ..cubicTo(
        center.dx + halfWidth * 0.65,
        center.dy + openHeight * 1.25 + smile * 0.012,
        center.dx - halfWidth * 0.65,
        center.dy + openHeight * 1.25 + smile * 0.012,
        left.dx,
        left.dy,
      )
      ..close();

    if (openHeight > 0.006) {
      canvas.save();
      canvas.clipPath(mouth);
      canvas.drawPath(mouth, Paint()..color = _mouthDark);
      canvas.drawRect(
        Rect.fromLTWH(
          center.dx - halfWidth,
          center.dy - 0.02,
          halfWidth * 2,
          0.018,
        ),
        Paint()..color = Colors.white,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(center.dx, center.dy + openHeight * 0.85),
          width: halfWidth * 1.3,
          height: openHeight * 0.9,
        ),
        Paint()..color = _tongue,
      );
      canvas.restore();
      canvas.drawPath(mouth, lipPaint);
    } else {
      final closedWidth = halfWidth * (1 - 0.1 * pressure);
      final line = Path()
        ..moveTo(center.dx - closedWidth, center.dy - lift)
        ..quadraticBezierTo(
          center.dx,
          center.dy + lift * 1.6 + 0.006,
          center.dx + closedWidth,
          center.dy - lift,
        );
      canvas.drawPath(line, lipPaint);
      if (contact > 0.5) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(center.dx, center.dy + 0.001),
              width: closedWidth * 1.7,
              height: 0.026 * (1 - 0.45 * pressure),
            ),
            const Radius.circular(0.013),
          ),
          Paint()..color = lipColor.withValues(alpha: 0.55 * contact),
        );
        if (pressure > 0.5) {
          final strain = Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.005
            ..strokeCap = StrokeCap.round
            ..color = _mouthDark.withValues(alpha: 0.5 * pressure);
          for (final side in [-1.0, 1.0]) {
            canvas.drawLine(
              Offset(
                center.dx + side * (closedWidth + 0.012),
                center.dy - 0.012,
              ),
              Offset(
                center.dx + side * (closedWidth + 0.022),
                center.dy - 0.02,
              ),
              strain,
            );
            canvas.drawLine(
              Offset(
                center.dx + side * (closedWidth + 0.012),
                center.dy + 0.012,
              ),
              Offset(
                center.dx + side * (closedWidth + 0.022),
                center.dy + 0.02,
              ),
              strain,
            );
          }
        }
      }
    }
    return Offset(right.dx + 0.012, center.dy + openHeight * 0.3);
  }

  void _airflow(Canvas canvas, Offset origin) {
    final flow = pose.airflow.clamp(-1.0, 1.0);
    if (flow.abs() < 0.05) return;
    const count = 7;
    final paint = Paint();
    for (var i = 0; i < count; i++) {
      final t = (clock * 0.6 * flow.abs() + i / count) % 1;
      final travel = flow > 0 ? t : 1 - t;
      final x = origin.dx + 0.02 + travel * 0.3;
      final y = origin.dy + math.sin(i * 2.3 + clock * 2) * 0.02 * travel;
      final fade = flow > 0 ? 1 - t : t;
      paint.color = Colors.white.withValues(alpha: 0.85 * fade * flow.abs());
      canvas.drawCircle(Offset(x, y), 0.007 + 0.011 * travel, paint);
    }
  }

  void _voice(Canvas canvas, Offset origin) {
    final voice = pose.voice.clamp(0.0, 1.0);
    if (voice < 0.03) return;
    const samples = 48;
    final endX = 0.97;
    final length = endX - origin.dx;
    if (length <= 0) return;
    final shader = LinearGradient(
      colors: [palette.dark, SozPalette.pink, SozPalette.sun],
    ).createShader(Rect.fromLTRB(origin.dx, 0, endX, 1));
    for (var ribbon = 0; ribbon < 3; ribbon++) {
      final path = Path();
      for (var i = 0; i <= samples; i++) {
        final t = i / samples;
        final x = origin.dx + t * length;
        final envelope =
            math.sin(math.pi * math.min(1, t * 1.15)) * (1 - 0.4 * t);
        final burst = math.sin(t * 22 - pose.wavePhase * 1.5);
        final gate =
            1 - pose.choppiness * (1 - ((burst + 0.15) * 6).clamp(0.0, 1.0));
        final wave = math.sin(
          t * (16 + ribbon * 3) - pose.wavePhase + ribbon * 0.9,
        );
        final amplitude = (0.012 + 0.04 * voice) * envelope * gate;
        final y =
            origin.dy + wave * amplitude + (ribbon - 1) * 0.012 * envelope;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..shader = shader
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.011 - ribbon * 0.002
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = Colors.white.withValues(alpha: 0.9 - ribbon * 0.2),
      );
    }
  }

  void _frozen(Canvas canvas, Offset head) {
    final frozen = pose.frozen.clamp(0.0, 1.0);
    if (frozen < 0.02) return;
    final center = _headCenter + head;
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: _headRx * 2.1,
        height: _headRy * 2.1,
      ),
      Paint()..color = _ice.withValues(alpha: 0.38 * frozen),
    );
    final crystal = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.006
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.9 * frozen);
    for (var i = 0; i < 6; i++) {
      final angle = i * math.pi / 3 + math.pi / 6;
      final base = center + Offset(math.cos(angle), math.sin(angle)) * 0.275;
      for (var arm = 0; arm < 3; arm++) {
        final a = arm * math.pi / 3;
        canvas.drawLine(
          base - Offset(math.cos(a), math.sin(a)) * 0.016,
          base + Offset(math.cos(a), math.sin(a)) * 0.016,
          crystal,
        );
      }
    }
  }

  void _pauseMark(Canvas canvas) {
    final mark = pose.pauseMark.clamp(0.0, 1.0);
    if (mark < 0.02) return;
    final center = const Offset(0.83, 0.17);
    canvas.drawCircle(
      center,
      0.075,
      Paint()..color = Colors.white.withValues(alpha: 0.85 * mark),
    );
    final bar = Paint()..color = palette.dark.withValues(alpha: mark);
    for (final side in [-1.0, 1.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: center + Offset(side * 0.02, 0),
            width: 0.022,
            height: 0.07,
          ),
          const Radius.circular(0.01),
        ),
        bar,
      );
    }
  }

  @override
  bool shouldRepaint(SpeakerPainter old) =>
      old.pose != pose || old.clock != clock || old.palette != palette;
}
