import 'package:flutter/foundation.dart';

import 'achievements.dart';

/// Small preferences and "already shown" marks kept beside practice history.
///
/// Practice itself stays in the progress journal. This only remembers which
/// celebrations were already seen, whether a welcome-back was dismissed, and
/// the optional daily reminder.
@immutable
final class EngagementMemory {
  EngagementMemory({
    this.celebrationsSeeded = false,
    Set<AchievementId> seen = const {},
    this.welcomeDismissedFor,
    this.reminderEnabled = false,
    this.reminderMinutes = defaultReminderMinutes,
    this.notificationsGranted = false,
    this.bannerDismissedOn,
    this.planCollapsed = true,
  }) : seen = Set.unmodifiable(seen),
       assert(
         reminderMinutes >= 0 && reminderMinutes < minutesPerDay,
         'reminderMinutes must be inside one day',
       );

  static const defaultReminderMinutes = 19 * 60;
  static const minutesPerDay = 24 * 60;
  static const version = 1;

  /// False until the first successful read of the current badges. Existing
  /// progress is marked seen then, so opening the app never throws a pile of
  /// old celebrations.
  final bool celebrationsSeeded;
  final Set<AchievementId> seen;

  /// [CalendarDay.iso] of the last practice the welcome-back note was
  /// dismissed for. A later return can show the note again.
  final String? welcomeDismissedFor;

  final bool reminderEnabled;

  /// Minutes after local midnight. 19:00 by default.
  final int reminderMinutes;

  /// True when the operating system accepted a scheduled notification.
  /// Web and a denied permission stay false, and the in-app banner covers them.
  final bool notificationsGranted;

  /// [CalendarDay.iso] when the in-app banner was dismissed.
  final String? bannerDismissedOn;

  /// The daily plan sits as a corner chip instead of the open card.
  final bool planCollapsed;

  EngagementMemory seedCelebrations(Set<AchievementId> unlocked) =>
      copyWith(celebrationsSeeded: true, seen: unlocked);

  EngagementMemory markSeen(AchievementId id) => copyWith(seen: {...seen, id});

  EngagementMemory copyWith({
    bool? celebrationsSeeded,
    Set<AchievementId>? seen,
    String? welcomeDismissedFor,
    bool clearWelcome = false,
    bool? reminderEnabled,
    int? reminderMinutes,
    bool? notificationsGranted,
    String? bannerDismissedOn,
    bool clearBanner = false,
    bool? planCollapsed,
  }) => EngagementMemory(
    celebrationsSeeded: celebrationsSeeded ?? this.celebrationsSeeded,
    seen: seen ?? this.seen,
    welcomeDismissedFor: clearWelcome
        ? null
        : welcomeDismissedFor ?? this.welcomeDismissedFor,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    notificationsGranted: notificationsGranted ?? this.notificationsGranted,
    bannerDismissedOn: clearBanner
        ? null
        : bannerDismissedOn ?? this.bannerDismissedOn,
    planCollapsed: planCollapsed ?? this.planCollapsed,
  );
}
