import 'package:flutter/foundation.dart';

import 'dart:ui' as ui;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

import 'progress_dashboard.dart';

/// Minutes per day for the last week. Screen readers get one summary label
/// with the per-day values instead of the painted bars.
class WeeklyBarChart extends StatelessWidget {
  const WeeklyBarChart({super.key, required this.data});

  final WeekChartData data;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final short = DateFormat.E(locale);
    final long = DateFormat.EEEE(locale);
    final best = data.bestDay;
    final summary = [
      if (data.isEmpty)
        l10n.progressWeekChartEmpty
      else ...[
        l10n.progressWeekChartSummary(data.total, data.activeDays),
        if (best != null)
          l10n.progressWeekChartBest(long.format(best.day), best.minutes),
      ],
      for (final day in data.days)
        l10n.progressDayMinutes(long.format(day.day), day.minutes),
    ].join(' ');
    final text = Theme.of(context).textTheme;
    final label = text.labelMedium?.copyWith(color: SozPalette.muted);
    return Semantics(
      container: true,
      label: summary,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 132,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: tokens.motion(context, tokens.motionSlow),
                curve: Curves.easeOutCubic,
                builder: (context, grow, _) => CustomPaint(
                  key: const ValueKey('weekly-bar-chart'),
                  painter: WeeklyBarPainter(
                    fractions: data.fractions,
                    goalFraction: data.goalFraction,
                    grow: grow,
                  ),
                ),
              ),
            ),
            SizedBox(height: tokens.space2),
            Row(
              children: [
                for (final (index, day) in data.days.indexed)
                  Expanded(
                    child: Column(
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${day.minutes}',
                            style: text.labelLarge?.copyWith(
                              color: day.minutes > 0
                                  ? SozPalette.ink
                                  : SozPalette.muted,
                            ),
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            short.format(day.day),
                            style: index == data.days.length - 1
                                ? label?.copyWith(
                                    color: SozPalette.violetDark,
                                    fontWeight: FontWeight.w900,
                                  )
                                : label,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class WeeklyBarPainter extends CustomPainter {
  const WeeklyBarPainter({
    required this.fractions,
    required this.goalFraction,
    this.grow = 1,
  });

  final List<double> fractions;
  final double goalFraction;

  /// Entrance animation progress, 0–1.
  final double grow;

  @override
  void paint(Canvas canvas, Size size) {
    if (fractions.isEmpty) return;
    final slot = size.width / fractions.length;
    final barWidth = (slot * 0.56).clamp(8.0, 36.0);
    final radius = Radius.circular(barWidth / 2.4);
    final track = Paint()..color = SozPalette.violetSoft;
    for (final (index, fraction) in fractions.indexed) {
      final isToday = index == fractions.length - 1;
      final left = slot * index + (slot - barWidth) / 2;
      canvas.drawRRect(
        RRect.fromLTRBR(left, 0, left + barWidth, size.height, radius),
        track,
      );
      if (fraction <= 0) continue;
      final height = (size.height * fraction * grow).clamp(
        barWidth,
        size.height,
      );
      final rect = Rect.fromLTWH(left, size.height - height, barWidth, height);
      final colors = isToday
          ? [PlanetPalette.sun.base, PlanetPalette.orange.base]
          : [PlanetPalette.violet.light, SozPalette.violet];
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, radius),
        Paint()
          ..shader = ui.Gradient.linear(
            rect.topCenter,
            rect.bottomCenter,
            colors,
          ),
      );
    }
    if (goalFraction > 0) {
      final y = size.height * (1 - goalFraction);
      final dash = Paint()
        ..color = SozPalette.coral
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      for (var x = 0.0; x < size.width; x += 10) {
        canvas.drawLine(
          Offset(x, y),
          Offset((x + 5).clamp(0, size.width), y),
          dash,
        );
      }
    }
  }

  @override
  bool shouldRepaint(WeeklyBarPainter old) =>
      !listEquals(old.fractions, fractions) ||
      old.goalFraction != goalFraction ||
      old.grow != grow;
}

/// Camperdown self-ratings over time, 0 at the bottom and 8 at the top, with
/// a dashed line at the first rating for comparison.
class RatingTrendChart extends StatelessWidget {
  const RatingTrendChart({super.key, required this.data});

  final RatingTrendData data;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final axis = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: SozPalette.muted);
    return Semantics(
      container: true,
      label: ratingSummary(l10n, data),
      child: ExcludeSemantics(
        child: SizedBox(
          height: 150,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final value in const [8, 4, 0])
                    Text('$value', style: axis),
                ],
              ),
              SizedBox(width: tokens.space2),
              Expanded(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: tokens.motion(context, tokens.motionSlow),
                  curve: Curves.easeOutCubic,
                  builder: (context, reveal, _) => CustomPaint(
                    key: const ValueKey('rating-trend-chart'),
                    painter: RatingTrendPainter(
                      positions: data.positions,
                      baseline: data.baseline,
                      reveal: reveal,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Plain-language description of [data] for screen readers and captions.
String ratingSummary(AppLocalizations l10n, RatingTrendData data) {
  if (data.isEmpty) return l10n.progressRatingEmpty;
  final parts = [
    l10n.progressRatingCount(data.points.length),
    l10n.progressRatingBaseline(data.baseline!),
    if (data.hasTrend) l10n.progressRatingLatest(data.latest!),
    ?ratingTrendText(l10n, data),
  ];
  return parts.join(' · ');
}

String? ratingTrendText(AppLocalizations l10n, RatingTrendData data) =>
    switch (data.trend) {
      null => null,
      RatingTrend.easier => l10n.progressRatingEasier(data.improvement!),
      RatingTrend.same => l10n.progressRatingSame,
      RatingTrend.harder => l10n.progressRatingHarder(-data.improvement!),
    };

class RatingTrendPainter extends CustomPainter {
  const RatingTrendPainter({
    required this.positions,
    required this.baseline,
    this.reveal = 1,
  });

  final List<({double x, double y})> positions;
  final int? baseline;

  /// Entrance animation progress, 0–1.
  final double reveal;

  static const _inset = 10.0;

  @override
  void paint(Canvas canvas, Size size) {
    final area = Rect.fromLTRB(
      _inset,
      _inset,
      size.width - _inset,
      size.height - _inset,
    );
    Offset toPoint(({double x, double y}) p) =>
        Offset(area.left + area.width * p.x, area.bottom - area.height * p.y);

    final grid = Paint()
      ..color = SozPalette.line
      ..strokeWidth = 1;
    for (var rating = 0; rating <= RatingTrendData.maxRating; rating += 2) {
      final y = area.bottom - area.height * rating / RatingTrendData.maxRating;
      canvas.drawLine(Offset(area.left, y), Offset(area.right, y), grid);
    }
    if (positions.isEmpty) return;

    if (baseline case final first?) {
      final y = area.bottom - area.height * first / RatingTrendData.maxRating;
      final dash = Paint()
        ..color = SozPalette.muted
        ..strokeWidth = 1.5;
      for (var x = area.left; x < area.right; x += 9) {
        canvas.drawLine(
          Offset(x, y),
          Offset((x + 4).clamp(area.left, area.right), y),
          dash,
        );
      }
    }

    final points = [for (final p in positions) toPoint(p)];
    final visible = (points.length * reveal).ceil().clamp(1, points.length);
    if (visible > 1) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1).take(visible - 1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..shader = ui.Gradient.linear(
            Offset(area.left, 0),
            Offset(area.right, 0),
            [SozPalette.sky, SozPalette.violet],
          ),
      );
    }
    for (final (index, point) in points.take(visible).indexed) {
      final isLatest = index == points.length - 1;
      canvas.drawCircle(
        point,
        isLatest ? 7 : 4.5,
        Paint()..color = isLatest ? SozPalette.violet : SozPalette.sky,
      );
      canvas.drawCircle(point, isLatest ? 3 : 2, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(RatingTrendPainter old) =>
      !listEquals(old.positions, positions) ||
      old.baseline != baseline ||
      old.reveal != reveal;
}
