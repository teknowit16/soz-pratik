import 'reminder_scheduler.dart';

/// Web and any runtime without `dart:io` keep the in-app banner only.
PracticeReminderScheduler createReminderScheduler() =>
    const UnavailableReminderScheduler();
