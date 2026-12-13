import 'package:flutter/foundation.dart';

import 'calendar_day.dart';

/// A freeze is earned once per seven practised days in an unbroken run.
const streakFreezeEvery = 7;

/// At most two freezes sit ready. A full bank simply waits.
const streakFreezeBankMax = 2;

/// Opening the app this many calendar days after the last practice is a
/// return, not a failure.
const welcomeBackAfterDays = 3;

/// Kind streak state derived only from when practice happened.
///
/// A freeze is spent automatically on a single missed day that sits between
/// two practised days, or on yesterday when today is still open. Two missed
/// days in a row end the run even if the bank holds two freezes: one freeze
/// covers one day. Frozen days keep the run alive and do not add to it.
@immutable
final class StreakSnapshot {
  const StreakSnapshot({
    required this.days,
    required this.bestDays,
    required this.practicedToday,
    required this.freezeBalance,
    required this.freezeSavedYesterday,
    required this.daysSincePractice,
    required this.lastPractice,
  });

  const StreakSnapshot.none()
    : days = 0,
      bestDays = 0,
      practicedToday = false,
      freezeBalance = 0,
      freezeSavedYesterday = false,
      daysSincePractice = null,
      lastPractice = null;

  /// Practised days in the current unbroken run, ending today or yesterday.
  final int days;

  /// Longest unbroken run in the whole history.
  final int bestDays;
  final bool practicedToday;

  /// Freezes ready to cover a future missed day. Never more than
  /// [streakFreezeBankMax].
  final int freezeBalance;

  /// Yesterday was empty and a freeze kept the run.
  final bool freezeSavedYesterday;

  /// Calendar days from the latest practice to today. Null when nobody has
  /// practised yet.
  final int? daysSincePractice;
  final CalendarDay? lastPractice;

  bool get welcomesBack =>
      daysSincePractice != null && daysSincePractice! >= welcomeBackAfterDays;

  /// Earlier practice exists, and the visible run is over.
  bool get gentleRestart =>
      lastPractice != null && days == 0 && !practicedToday;
}

/// Replays [practicedAt] up to [now] and applies the freeze rules.
StreakSnapshot evaluateStreak(Iterable<DateTime> practicedAt, DateTime now) {
  final today = CalendarDay.of(now);
  final practiced = <CalendarDay>{
    for (final instant in practicedAt)
      if (!CalendarDay.of(instant).isAfter(today)) CalendarDay.of(instant),
  };
  if (practiced.isEmpty) return const StreakSnapshot.none();

  var first = practiced.first;
  var last = first;
  for (final day in practiced) {
    if (day.compareTo(first) < 0) first = day;
    if (day.compareTo(last) > 0) last = day;
  }

  var balance = 0;
  var run = 0;
  var paidInRun = 0;
  var best = 0;
  var savedYesterday = false;

  var cursor = first;
  while (!cursor.isAfter(today)) {
    if (practiced.contains(cursor)) {
      run += 1;
      if (run > best) best = run;
      final due = run ~/ streakFreezeEvery;
      final room = streakFreezeBankMax - balance;
      final unpaid = due - paidInRun;
      if (room > 0 && unpaid > 0) {
        final grant = unpaid < room ? unpaid : room;
        balance += grant;
        paidInRun += grant;
      }
    } else if (cursor != today) {
      final next = cursor.addDays(1);
      final bridges = practiced.contains(next) || next == today;
      if (run > 0 && balance > 0 && bridges) {
        balance -= 1;
        if (next == today) savedYesterday = true;
      } else {
        run = 0;
        paidInRun = 0;
      }
    }
    cursor = cursor.addDays(1);
  }

  return StreakSnapshot(
    days: run,
    bestDays: best,
    practicedToday: practiced.contains(today),
    freezeBalance: balance,
    freezeSavedYesterday: savedYesterday,
    daysSincePractice: today.differenceDays(last),
    lastPractice: last,
  );
}
