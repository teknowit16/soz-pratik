import 'package:flutter/foundation.dart';

import '../domain/practice_progress.dart';

/// Approximate daily minutes for a weekly target, for "≈ n min a day" hints.
int dailyMinutesHint(int weeklyMinutes) => (weeklyMinutes / 7).round();

/// Minutes practised on one local calendar day.
@immutable
final class DayMinutes {
  const DayMinutes(this.day, this.minutes);

  /// Local midnight of the day.
  final DateTime day;
  final int minutes;
}

/// Values behind the 7-day bar chart, oldest day first.
@immutable
final class WeekChartData {
  WeekChartData._(List<DayMinutes> days, this.dailyGoal)
    : days = List.unmodifiable(days);

  factory WeekChartData.from(
    PracticeProgress progress,
    DateTime now, {
    int length = 7,
  }) {
    final today = now.toLocal();
    // Bucketed by calendar day rather than elapsed hours, so a 23-hour
    // daylight-saving day still lands in the right bar.
    final minutes = List.filled(length, 0);
    for (final entry in progress.entries) {
      final daysAgo = relativeDay(entry.completedAt, now).daysAgo;
      if (daysAgo >= 0 && daysAgo < length) {
        minutes[length - 1 - daysAgo] += entry.minutes;
      }
    }
    return WeekChartData._([
      for (var i = 0; i < length; i++)
        DayMinutes(
          DateTime(today.year, today.month, today.day - (length - 1 - i)),
          minutes[i],
        ),
    ], dailyMinutesHint(progress.weeklyTarget));
  }

  final List<DayMinutes> days;

  /// Daily share of the weekly target, drawn as a guide line.
  final int dailyGoal;

  int get total => days.fold(0, (sum, day) => sum + day.minutes);
  int get activeDays => days.where((day) => day.minutes > 0).length;
  bool get isEmpty => total == 0;

  /// The day with the most minutes (the latest such day on ties), or `null`
  /// when nothing was practised.
  DayMinutes? get bestDay {
    DayMinutes? best;
    for (final day in days) {
      if (day.minutes > 0 && (best == null || day.minutes >= best.minutes)) {
        best = day;
      }
    }
    return best;
  }

  /// Top of the value axis: covers every bar and the goal line, rounded up
  /// to a multiple of five so the chart does not rescale on every minute.
  int get scaleMax {
    final peak = days.fold(
      dailyGoal,
      (max, d) => d.minutes > max ? d.minutes : max,
    );
    final rounded = ((peak + 4) ~/ 5) * 5;
    return rounded < 5 ? 5 : rounded;
  }

  /// Bar heights as fractions (0–1) of the chart height.
  List<double> get fractions => [
    for (final day in days) (day.minutes / scaleMax).clamp(0.0, 1.0),
  ];

  double get goalFraction => (dailyGoal / scaleMax).clamp(0.0, 1.0);
}

enum RatingTrend { easier, same, harder }

/// Camperdown self-ratings (0 = no stuttering, 8 = extremely severe) with
/// the comparison between the first and the latest rating.
@immutable
final class RatingTrendData {
  RatingTrendData(List<({DateTime at, int rating})> ratings)
    : points = List.unmodifiable(ratings);

  static const minRating = 0;
  static const maxRating = 8;

  /// Oldest first.
  final List<({DateTime at, int rating})> points;

  bool get isEmpty => points.isEmpty;
  bool get hasTrend => points.length >= 2;

  int? get baseline => points.isEmpty ? null : points.first.rating;
  int? get latest => points.isEmpty ? null : points.last.rating;

  /// Positive when the latest rating is lower (speech felt easier).
  int? get improvement => hasTrend ? baseline! - latest! : null;

  RatingTrend? get trend => switch (improvement) {
    null => null,
    > 0 => RatingTrend.easier,
    0 => RatingTrend.same,
    _ => RatingTrend.harder,
  };

  /// Chart coordinates as fractions: x spreads points evenly from left to
  /// right (a single point sits in the middle); y is 0 at the bottom for
  /// rating 0 and 1 at the top for rating 8.
  List<({double x, double y})> get positions => [
    for (final (index, point) in points.indexed)
      (
        x: points.length == 1 ? 0.5 : index / (points.length - 1),
        y: point.rating / maxRating,
      ),
  ];
}

enum RelativeDayKind { today, yesterday, thisWeek, earlier }

/// How long ago [date] was in local calendar days, independent of daylight
/// saving changes.
({RelativeDayKind kind, int daysAgo}) relativeDay(DateTime date, DateTime now) {
  DateTime dayOf(DateTime value) {
    final local = value.toLocal();
    return DateTime.utc(local.year, local.month, local.day);
  }

  final daysAgo = dayOf(now).difference(dayOf(date)).inDays;
  final kind = switch (daysAgo) {
    <= 0 => RelativeDayKind.today,
    1 => RelativeDayKind.yesterday,
    < 7 => RelativeDayKind.thisWeek,
    _ => RelativeDayKind.earlier,
  };
  return (kind: kind, daysAgo: daysAgo);
}

/// Most recent entries for the activity list.
List<PracticeEntry> recentEntries(PracticeProgress progress, {int limit = 8}) =>
    progress.entries.take(limit).toList(growable: false);

/// Share of the weekly target reached this week (may exceed 1).
double weeklyRatio(PracticeProgress progress, DateTime now) =>
    progress.weeklyTarget <= 0
    ? 0
    : progress.weeklyMinutes(now) / progress.weeklyTarget;
