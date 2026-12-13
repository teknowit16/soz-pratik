import 'package:flutter/foundation.dart';

enum PracticeKind {
  /// A journey exercise; [PracticeEntry.activityId] is the exercise id.
  exercise,

  /// A free AI-coach conversation; the activity id is the scenario name.
  coach,

  /// A standalone voice recording made from the recordings screen.
  recording,

  /// An entry stored before the journey existed; only its minutes count.
  legacy,
}

@immutable
final class PracticeEntry {
  const PracticeEntry({
    required this.kind,
    required this.activityId,
    required this.minutes,
    required this.completedAt,
    this.levelId,
    this.xp = 0,
    this.selfRating,
    this.legacyTitle,
  }) : assert(minutes >= 0),
       assert(xp >= 0),
       assert(selfRating == null || (selfRating >= 0 && selfRating <= 8));

  final PracticeKind kind;
  final String activityId;
  final String? levelId;
  final int minutes;
  final int xp;

  /// Camperdown 0–8 stuttering severity, when the exercise asked for one.
  final int? selfRating;
  final DateTime completedAt;

  /// Display title kept from pre-journey entries.
  final String? legacyTitle;
}

@immutable
final class PracticeProgress {
  PracticeProgress({
    List<PracticeEntry> entries = const [],
    this.weeklyTarget = defaultTarget,
  }) : entries = List.unmodifiable(entries);

  /// Weekly minutes; the curriculum recommends 10–15 minutes a day.
  static const targets = [30, 50, 70, 90, 105];
  static const defaultTarget = 70;

  /// Newest first.
  final List<PracticeEntry> entries;
  final int weeklyTarget;

  late final Map<String, int> exerciseCounts = () {
    final counts = <String, int>{};
    for (final entry in entries) {
      if (entry.kind == PracticeKind.exercise) {
        counts.update(entry.activityId, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    return Map<String, int>.unmodifiable(counts);
  }();

  int get totalXp => entries.fold(0, (sum, entry) => sum + entry.xp);

  int get totalMinutes => entries.fold(0, (sum, entry) => sum + entry.minutes);

  /// Self-ratings, oldest first, for trend charts.
  List<({DateTime at, int rating})> get selfRatings => [
    for (final entry in entries.reversed)
      if (entry.selfRating case final rating?)
        (at: entry.completedAt, rating: rating),
  ];

  int weeklyMinutes(DateTime now) {
    final today = now.toLocal();
    final start = _offsetDay(today, DateTime.monday - today.weekday);
    final end = _offsetDay(start, DateTime.daysPerWeek);
    return entries.fold(0, (total, entry) {
      final date = entry.completedAt.toLocal();
      return !date.isBefore(start) && date.isBefore(end)
          ? total + entry.minutes
          : total;
    });
  }

  /// Minutes practised on each of the last [days] days, oldest first.
  List<int> dailyMinutes(DateTime now, {int days = 7}) {
    final today = _offsetDay(now.toLocal(), 0);
    final result = List.filled(days, 0);
    for (final entry in entries) {
      final day = _offsetDay(entry.completedAt.toLocal(), 0);
      final index = days - 1 - today.difference(day).inDays;
      if (index >= 0 && index < days && !day.isAfter(today)) {
        result[index] += entry.minutes;
      }
    }
    return result;
  }

  int streakDays(DateTime now) {
    final today = _offsetDay(now.toLocal(), 0);
    final days = entries
        .map((entry) => _offsetDay(entry.completedAt.toLocal(), 0))
        .toSet();
    var day = days.contains(today) ? today : _offsetDay(today, -1);
    var count = 0;
    while (days.contains(day)) {
      count += 1;
      day = _offsetDay(day, -1);
    }
    return count;
  }

  static DateTime _offsetDay(DateTime from, int offset) =>
      DateTime(from.year, from.month, from.day + offset);
}

abstract interface class ProgressRepository {
  Future<PracticeProgress> load();
  Future<PracticeProgress> add(PracticeEntry entry);
  Future<PracticeProgress> setWeeklyTarget(int minutes);
}
