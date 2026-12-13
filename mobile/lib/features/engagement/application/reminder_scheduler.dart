/// Whether the operating system will deliver the daily practice reminder.
enum ReminderPermission { granted, denied, unsupported }

/// Schedules or cancels the single daily practice reminder.
///
/// The mobile implementation lives behind a conditional import so web builds
/// never compile the notification plugin. This unavailable scheduler is the
/// stand-in until that implementation is selected, and it is what web uses.
abstract interface class PracticeReminderScheduler {
  Future<ReminderPermission> ensurePermission();

  Future<void> scheduleDaily({
    required int minutesFromMidnight,
    required String title,
    required String body,
  });

  Future<void> cancel();
}

/// No system notifications. The in-app banner still works.
final class UnavailableReminderScheduler implements PracticeReminderScheduler {
  const UnavailableReminderScheduler();

  @override
  Future<ReminderPermission> ensurePermission() async =>
      ReminderPermission.unsupported;

  @override
  Future<void> scheduleDaily({
    required int minutesFromMidnight,
    required String title,
    required String body,
  }) async {}

  @override
  Future<void> cancel() async {}
}
