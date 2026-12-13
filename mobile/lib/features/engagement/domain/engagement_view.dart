import 'package:flutter/foundation.dart';
import 'package:soz_pratik/features/journey/domain/journey_models.dart';
import 'package:soz_pratik/features/progress/domain/practice_progress.dart';

import 'achievements.dart';
import 'calendar_day.dart';
import 'engagement_memory.dart';
import 'ranks.dart';
import 'streak.dart';
import 'today_plan.dart';
import 'weekly_recap.dart';

/// Everything the engagement surfaces render, computed from practice and the
/// small memory document.
@immutable
final class EngagementView {
  const EngagementView({
    required this.memory,
    required this.streak,
    required this.rank,
    required this.today,
    required this.recap,
    required this.unlocked,
    required this.pendingCelebration,
    required this.showWelcome,
    required this.showReminderBanner,
  });

  final EngagementMemory memory;
  final StreakSnapshot streak;
  final RankProgress rank;
  final TodayPlan today;
  final WeeklyRecap recap;
  final Set<AchievementId> unlocked;

  /// The next badge to celebrate, or null. Empty until celebrations have been
  /// seeded, so history does not cheer itself.
  final AchievementId? pendingCelebration;
  final bool showWelcome;
  final bool showReminderBanner;
}

EngagementView composeEngagement({
  required PracticeProgress progress,
  required DateTime now,
  required EngagementMemory memory,
  JourneyCatalog? catalog,
  int thoughtRecords = 0,
  int ladderStepsDone = 0,
}) {
  final streak = evaluateStreak(
    progress.entries.map((entry) => entry.completedAt),
    now,
  );
  final unlocked = evaluateAchievements(
    achievementFacts(
      progress: progress,
      now: now,
      catalog: catalog,
      thoughtRecords: thoughtRecords,
      ladderStepsDone: ladderStepsDone,
    ),
  );
  final lastPractice = streak.lastPractice?.iso;
  final showWelcome =
      streak.welcomesBack &&
      lastPractice != null &&
      memory.welcomeDismissedFor != lastPractice;
  return EngagementView(
    memory: memory,
    streak: streak,
    rank: RankProgress(progress.totalXp),
    today: buildTodayPlan(progress: progress, now: now, catalog: catalog),
    recap: weeklyRecap(progress: progress, now: now, catalog: catalog),
    unlocked: Set.unmodifiable(unlocked),
    pendingCelebration: _pending(unlocked, memory),
    showWelcome: showWelcome,
    showReminderBanner: _banner(
      memory: memory,
      practicedToday: minutesOnDay(progress, now) > 0,
      now: now,
    ),
  );
}

AchievementId? _pending(Set<AchievementId> unlocked, EngagementMemory memory) {
  if (!memory.celebrationsSeeded) return null;
  for (final id in AchievementId.values) {
    if (unlocked.contains(id) && !memory.seen.contains(id)) return id;
  }
  return null;
}

bool _banner({
  required EngagementMemory memory,
  required bool practicedToday,
  required DateTime now,
}) {
  if (!memory.reminderEnabled ||
      memory.notificationsGranted ||
      practicedToday) {
    return false;
  }
  final local = now.toLocal();
  final minutes = local.hour * 60 + local.minute;
  if (minutes < memory.reminderMinutes) return false;
  return memory.bannerDismissedOn != CalendarDay.of(now).iso;
}
