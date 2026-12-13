import 'package:flutter/foundation.dart';
import 'package:soz_pratik/features/journey/domain/exercise_spec.dart';
import 'package:soz_pratik/features/journey/domain/journey_models.dart';
import 'package:soz_pratik/features/journey/domain/journey_progress.dart';
import 'package:soz_pratik/features/progress/domain/practice_progress.dart';

import 'calendar_day.dart';

/// What the one-tap practice button will do.
enum NextPracticeKind { start, continueLevel, replay }

/// The exercise the plan suggests, inside the level the sheet should open.
@immutable
final class NextPractice {
  const NextPractice({
    required this.levelId,
    required this.exerciseId,
    required this.kind,
  });

  final String levelId;
  final String exerciseId;
  final NextPracticeKind kind;
}

/// Today's minutes against the daily share of the weekly target, plus the
/// next exercise and one coach scenario.
@immutable
final class TodayPlan {
  const TodayPlan({
    required this.todayMinutes,
    required this.dailyGoalMinutes,
    required this.next,
    required this.coachScenario,
  });

  final int todayMinutes;
  final int dailyGoalMinutes;
  final NextPractice? next;
  final RoleplayScenario coachScenario;

  bool get practicedToday => todayMinutes > 0;

  double get doseFraction => dailyGoalMinutes <= 0
      ? 0
      : (todayMinutes / dailyGoalMinutes).clamp(0.0, 1.0);

  bool get doseMet => todayMinutes >= dailyGoalMinutes && dailyGoalMinutes > 0;
}

/// Daily share of a weekly minute target. At least one minute so the dose
/// bar always has a scale.
int dailyDoseMinutes(int weeklyTarget) {
  if (weeklyTarget <= 0) return 1;
  final rounded = (weeklyTarget / 7).round();
  return rounded < 1 ? 1 : rounded;
}

int minutesOnDay(PracticeProgress progress, DateTime now) {
  final day = CalendarDay.of(now);
  var total = 0;
  for (final entry in progress.entries) {
    if (CalendarDay.of(entry.completedAt) == day) total += entry.minutes;
  }
  return total;
}

/// Continues the open level on its first unfinished exercise. When every
/// level is complete, suggests the least-repeated exercise so practice can
/// stay warm. The catalog's length is never assumed.
NextPractice? recommendPractice(
  JourneyCatalog catalog,
  Map<String, int> counts,
) {
  if (catalog.levels.isEmpty) return null;
  final progress = JourneyProgress.compute(catalog, counts);
  final current = progress.currentLevel;
  if (current == null) {
    final least = _leastRepeated(catalog.exercises, counts);
    if (least == null) return null;
    return NextPractice(
      levelId: least.levelId,
      exerciseId: least.id,
      kind: NextPracticeKind.replay,
    );
  }
  final exercises = current.exercises;
  if (exercises.isEmpty) return null;
  final started = exercises.any((exercise) => (counts[exercise.id] ?? 0) > 0);
  for (final exercise in exercises) {
    if ((counts[exercise.id] ?? 0) == 0) {
      return NextPractice(
        levelId: current.id,
        exerciseId: exercise.id,
        kind: started ? NextPracticeKind.continueLevel : NextPracticeKind.start,
      );
    }
  }
  final least = _leastRepeated(exercises, counts);
  if (least == null) return null;
  return NextPractice(
    levelId: current.id,
    exerciseId: least.id,
    kind: NextPracticeKind.replay,
  );
}

/// An unused easier scenario first. Once every scenario has been tried,
/// the suggestion stays the same for a whole local day.
RoleplayScenario suggestCoachScenario(
  Iterable<String> practicedScenarioNames,
  DateTime now,
) {
  final done = practicedScenarioNames.toSet();
  final fresh = RoleplayScenario.values.where(
    (scenario) => !done.contains(scenario.name),
  );
  if (fresh.isNotEmpty) {
    final ordered = fresh.toList()
      ..sort((a, b) {
        final byDifficulty = scenarioDifficulty(a)
            .compareTo(scenarioDifficulty(b));
        if (byDifficulty != 0) return byDifficulty;
        return a.index.compareTo(b.index);
      });
    return ordered.first;
  }
  final all = RoleplayScenario.values;
  final index = CalendarDay.of(now).epochDay % all.length;
  return all[index];
}

/// 1 is the gentlest role-play. Kept beside the coach styles so a new
/// scenario has to name its difficulty here too.
int scenarioDifficulty(RoleplayScenario scenario) => switch (scenario) {
  RoleplayScenario.cafe ||
  RoleplayScenario.introduction ||
  RoleplayScenario.directions => 1,
  RoleplayScenario.doctor ||
  RoleplayScenario.smallTalk ||
  RoleplayScenario.shopping => 2,
  RoleplayScenario.phone ||
  RoleplayScenario.interview ||
  RoleplayScenario.presentation ||
  RoleplayScenario.complaint => 3,
};

TodayPlan buildTodayPlan({
  required PracticeProgress progress,
  required DateTime now,
  JourneyCatalog? catalog,
}) {
  final coachNames = [
    for (final entry in progress.entries)
      if (entry.kind == PracticeKind.coach) entry.activityId,
  ];
  return TodayPlan(
    todayMinutes: minutesOnDay(progress, now),
    dailyGoalMinutes: dailyDoseMinutes(progress.weeklyTarget),
    next: catalog == null
        ? null
        : recommendPractice(catalog, progress.exerciseCounts),
    coachScenario: suggestCoachScenario(coachNames, now),
  );
}

JourneyExercise? _leastRepeated(
  Iterable<JourneyExercise> exercises,
  Map<String, int> counts,
) {
  JourneyExercise? least;
  for (final exercise in exercises) {
    if (least == null) {
      least = exercise;
      continue;
    }
    final count = counts[exercise.id] ?? 0;
    if (count < (counts[least.id] ?? 0)) least = exercise;
  }
  return least;
}
