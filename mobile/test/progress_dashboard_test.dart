import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/features/progress/progress.dart';

PracticeEntry entry(
  DateTime at, {
  int minutes = 3,
  int? selfRating,
  PracticeKind kind = PracticeKind.exercise,
}) => PracticeEntry(
  kind: kind,
  activityId: 'a',
  minutes: minutes,
  selfRating: selfRating,
  completedAt: at,
);

void main() {
  final now = DateTime(2026, 12, 12, 15);

  test('daily hint rounds weekly targets to minutes a day', () {
    expect(
      [for (final t in PracticeProgress.targets) dailyMinutesHint(t)],
      [4, 7, 10, 13, 15],
    );
  });

  group('WeekChartData', () {
    test('lists seven local days oldest first with minutes per day', () {
      final data = WeekChartData.from(
        PracticeProgress(
          entries: [
            entry(DateTime(2026, 12, 12, 9), minutes: 5),
            entry(DateTime(2026, 12, 12, 20), minutes: 4),
            entry(DateTime(2026, 12, 10, 8), minutes: 7),
            entry(DateTime(2026, 12, 5), minutes: 99),
          ],
        ),
        now,
      );
      expect(data.days, hasLength(7));
      expect(data.days.first.day, DateTime(2026, 12, 6));
      expect(data.days.last.day, DateTime(2026, 12, 12));
      expect([for (final d in data.days) d.minutes], [0, 0, 0, 0, 7, 0, 9]);
      expect(data.total, 16);
      expect(data.activeDays, 2);
      expect(data.isEmpty, isFalse);
      expect(data.bestDay!.day, DateTime(2026, 12, 12));
    });

    test('an empty week has no best day and a stable scale', () {
      final data = WeekChartData.from(PracticeProgress(), now);
      expect(data.isEmpty, isTrue);
      expect(data.bestDay, isNull);
      expect(data.fractions, everyElement(0));
      expect(data.scaleMax, 10, reason: 'goal line of 10 min fits');
    });

    test('scale covers the tallest bar and the goal line', () {
      final data = WeekChartData.from(
        PracticeProgress(
          entries: [entry(DateTime(2026, 12, 12, 9), minutes: 23)],
          weeklyTarget: 105,
        ),
        now,
      );
      expect(data.dailyGoal, 15);
      expect(data.scaleMax, 25);
      expect(data.fractions.last, closeTo(23 / 25, 1e-9));
      expect(data.goalFraction, closeTo(15 / 25, 1e-9));
    });

    test('entries in the future or older than a week are ignored', () {
      final data = WeekChartData.from(
        PracticeProgress(
          entries: [
            entry(DateTime(2026, 12, 13, 9)),
            entry(DateTime(2026, 12, 5, 9)),
          ],
        ),
        now,
      );
      expect(data.total, 0);
    });
  });

  group('RatingTrendData', () {
    RatingTrendData data(List<int> ratings) => RatingTrendData([
      for (final (i, r) in ratings.indexed)
        (at: DateTime(2026, 12, 1 + i), rating: r),
    ]);

    test('no ratings means no trend', () {
      final empty = data([]);
      expect(empty.isEmpty, isTrue);
      expect(empty.baseline, isNull);
      expect(empty.trend, isNull);
      expect(empty.positions, isEmpty);
    });

    test('one rating has a baseline but no trend and sits in the middle', () {
      final single = data([5]);
      expect(single.baseline, 5);
      expect(single.hasTrend, isFalse);
      expect(single.trend, isNull);
      expect(single.positions.single, (x: 0.5, y: 5 / 8));
    });

    test('lower is easier: improvement is baseline minus latest', () {
      final easier = data([6, 5, 3]);
      expect(easier.improvement, 3);
      expect(easier.trend, RatingTrend.easier);
      expect(data([3, 6]).trend, RatingTrend.harder);
      expect(data([3, 7, 3]).trend, RatingTrend.same);
    });

    test('positions spread evenly and map 0..8 to 0..1', () {
      final positions = data([8, 4, 0]).positions;
      expect(positions.map((p) => p.x), [0, 0.5, 1]);
      expect(positions.map((p) => p.y), [1, 0.5, 0]);
    });
  });

  group('relativeDay', () {
    test('classifies by local calendar days', () {
      expect(
        relativeDay(DateTime(2026, 12, 12, 0, 1), now).kind,
        RelativeDayKind.today,
      );
      expect(
        relativeDay(DateTime(2026, 12, 11, 23, 59), now).kind,
        RelativeDayKind.yesterday,
      );
      final week = relativeDay(DateTime(2026, 12, 8), now);
      expect(week.kind, RelativeDayKind.thisWeek);
      expect(week.daysAgo, 4);
      expect(
        relativeDay(DateTime(2026, 12, 5), now).kind,
        RelativeDayKind.earlier,
      );
    });

    test('future dates count as today', () {
      expect(
        relativeDay(DateTime(2026, 12, 14), now).kind,
        RelativeDayKind.today,
      );
    });
  });

  test('recent entries keep the newest first and respect the limit', () {
    final progress = PracticeProgress(
      entries: [for (var d = 12; d >= 1; d--) entry(DateTime(2026, 12, d))],
    );
    final recent = recentEntries(progress, limit: 3);
    expect(recent.map((e) => e.completedAt.day), [12, 11, 10]);
  });

  test('weekly ratio can exceed one and never divides by zero', () {
    final progress = PracticeProgress(
      entries: [entry(DateTime(2026, 12, 8), minutes: 100)],
    );
    expect(weeklyRatio(progress, now), closeTo(100 / 70, 1e-9));
    expect(weeklyRatio(PracticeProgress(), now), 0);
  });
}
