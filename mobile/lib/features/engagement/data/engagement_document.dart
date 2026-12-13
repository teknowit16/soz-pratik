import 'dart:convert';

import '../domain/achievements.dart';
import '../domain/calendar_day.dart';
import '../domain/engagement_memory.dart';

/// Versioned JSON for [EngagementMemory]. A missing, corrupt or foreign
/// document loads as the defaults so the app keeps opening.
abstract final class EngagementDocument {
  static String encode(EngagementMemory memory) => jsonEncode({
    'version': EngagementMemory.version,
    'celebrationsSeeded': memory.celebrationsSeeded,
    'seen': [
      for (final id in AchievementId.values)
        if (memory.seen.contains(id)) id.name,
    ],
    if (memory.welcomeDismissedFor != null)
      'welcomeDismissedFor': memory.welcomeDismissedFor,
    'reminderEnabled': memory.reminderEnabled,
    'reminderMinutes': memory.reminderMinutes,
    'notificationsGranted': memory.notificationsGranted,
    if (memory.bannerDismissedOn != null)
      'bannerDismissedOn': memory.bannerDismissedOn,
    'planCollapsed': memory.planCollapsed,
  });

  static EngagementMemory decode(String? raw) {
    if (raw == null || raw.isEmpty) return EngagementMemory();
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return EngagementMemory();
    }
    if (decoded is! Map) return EngagementMemory();
    final json = decoded.cast<Object?, Object?>();
    if (json['version'] != EngagementMemory.version) return EngagementMemory();
    final names = AchievementId.values.asNameMap();
    final seen = <AchievementId>{};
    final stored = json['seen'];
    if (stored is List) {
      for (final item in stored) {
        final id = item is String ? names[item] : null;
        if (id != null) seen.add(id);
      }
    }
    final minutes = json['reminderMinutes'];
    return EngagementMemory(
      celebrationsSeeded: json['celebrationsSeeded'] == true,
      seen: seen,
      welcomeDismissedFor: _day(json['welcomeDismissedFor']),
      reminderEnabled: json['reminderEnabled'] == true,
      reminderMinutes:
          minutes is int &&
              minutes >= 0 &&
              minutes < EngagementMemory.minutesPerDay
          ? minutes
          : EngagementMemory.defaultReminderMinutes,
      notificationsGranted: json['notificationsGranted'] == true,
      bannerDismissedOn: _day(json['bannerDismissedOn']),
      planCollapsed: json['planCollapsed'] != false,
    );
  }

  static String? _day(Object? value) {
    if (value is! String) return null;
    try {
      return CalendarDay.parse(value).iso;
    } on FormatException {
      return null;
    }
  }
}
