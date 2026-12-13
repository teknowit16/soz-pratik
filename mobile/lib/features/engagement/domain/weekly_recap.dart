import 'package:flutter/foundation.dart';
import 'package:soz_pratik/features/journey/domain/journey_models.dart';
import 'package:soz_pratik/features/progress/domain/practice_progress.dart';

import 'calendar_day.dart';

/// The one encouraging line under the weekly numbers.
enum RecapSuggestion {
  openWeek,
  feltEasier,
  feltHarder,
  goalReached,
  tryCoach,
  steady,
}

/// Monday-to-Monday summary of the week that contains [now].
@immutable
final class WeeklyRecap {
  const WeeklyRecap({
    required this.minutes,
    required this.activeDays,
    required this.exercisesCompleted,
    required this.levelsFinished,
    required this.firstRating,
    required this.latestRating,
    required this.suggestion,
  });

  final int minutes;
  final int activeDays;
  final int exercisesCompleted;

  /// Levels whose last missing exercise was finished this week. Null when
  /// the catalog is not loaded yet, so the card can omit the number.
  final int? levelsFinished;
  final int? firstRating;
  final int? latestRating;
  final RecapSuggestion suggestion;

  /// Positive when the latest rating is lower (speech felt easier).
  int? get ratingShift {
    final first = firstRating;
    final latest = latestRating;
    if (first == null || latest == null || first == latest) return null;
    return first - latest;
  }
}

WeeklyRecap weeklyRecap({
  required PracticeProgress progress,
  required DateTime now,
  JourneyCatalog? catalog,
}) {
  final start = _weekStart(now);
  final end = start.addDays(7);
  final entries = [
    for (final entry in progress.entries)
      if (_inWeek(entry.completedAt, start, end)) entry,
  ];
  final days = entries
      .map((entry) => CalendarDay.of(entry.completedAt))
      .toSet();
  final exercises = entries
      .where((entry) => entry.kind == PracticeKind.exercise)
      .length;
  final coach = entries
      .where((entry) => entry.kind == PracticeKind.coach)
      .length;
  final minutes = entries.fold(0, (sum, entry) => sum + entry.minutes);
  final ratings = [
    for (final entry in entries.reversed)
      if (entry.selfRating != null) entry.selfRating!,
  ];
  final first = ratings.isEmpty ? null : ratings.first;
  final latest = ratings.length < 2 ? null : ratings.last;
  return WeeklyRecap(
    minutes: minutes,
    activeDays: days.length,
    exercisesCompleted: exercises,
    levelsFinished: catalog == null
        ? null
        : levelsFinishedThisWeek(catalog, progress.entries, start, end),
    firstRating: first,
    latestRating: latest,
    suggestion: _suggestion(
      minutes: minutes,
      activeDays: days.length,
      exercises: exercises,
      coach: coach,
      otherEntries: entries.length - exercises - coach,
      target: progress.weeklyTarget,
      firstRating: first,
      latestRating: latest,
    ),
  );
}

/// Levels completed for the first time during the week. A replay of a level
/// that was already complete does not count again.
int levelsFinishedThisWeek(
  JourneyCatalog catalog,
  List<PracticeEntry> entries,
  CalendarDay weekStart,
  CalendarDay weekEnd,
) {
  final remaining = {
    for (final level in catalog.levels)
      level.id: {for (final exercise in level.exercises) exercise.id},
  };
  final seen = <String, int>{};
  final ordered = [
    for (final entry in entries)
      if (entry.kind == PracticeKind.exercise) entry,
  ]..sort((a, b) => a.completedAt.compareTo(b.completedAt));
  var finished = 0;
  for (final entry in ordered) {
    final levelId = entry.levelId;
    final needed = levelId == null ? null : remaining[levelId];
    if (needed == null || needed.isEmpty) continue;
    final count = (seen[entry.activityId] ?? 0) + 1;
    seen[entry.activityId] = count;
    if (count == 1) needed.remove(entry.activityId);
    if (needed.isEmpty) {
      remaining.remove(levelId);
      final at = CalendarDay.of(entry.completedAt);
      if (at.compareTo(weekStart) >= 0 && at.compareTo(weekEnd) < 0) {
        finished += 1;
      }
    }
  }
  return finished;
}

RecapSuggestion _suggestion({
  required int minutes,
  required int activeDays,
  required int exercises,
  required int coach,
  required int otherEntries,
  required int target,
  required int? firstRating,
  required int? latestRating,
}) {
  final anything =
      minutes > 0 || exercises > 0 || coach > 0 || otherEntries > 0;
  if (!anything) return RecapSuggestion.openWeek;
  if (firstRating != null && latestRating != null) {
    if (latestRating < firstRating) return RecapSuggestion.feltEasier;
    if (latestRating > firstRating) return RecapSuggestion.feltHarder;
  }
  if (target > 0 && minutes >= target) return RecapSuggestion.goalReached;
  if (activeDays >= 2 && coach == 0) return RecapSuggestion.tryCoach;
  return RecapSuggestion.steady;
}

CalendarDay _weekStart(DateTime now) {
  final today = CalendarDay.of(now);
  final weekday = DateTime(today.year, today.month, today.day).weekday;
  return today.addDays(DateTime.monday - weekday);
}

bool _inWeek(DateTime instant, CalendarDay start, CalendarDay end) {
  final day = CalendarDay.of(instant);
  return day.compareTo(start) >= 0 && day.compareTo(end) < 0;
}
