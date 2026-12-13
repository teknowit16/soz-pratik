import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Set when onboarding's "Start now" should open the intake after save.
/// Memory only: it dies with the process.
final intakeLaunchPendingProvider = NotifierProvider<IntakeLaunchPending, bool>(
  IntakeLaunchPending.new,
);

final class IntakeLaunchPending extends Notifier<bool> {
  @override
  bool build() => false;

  void request() => state = true;

  void consume() => state = false;
}

/// "Later" on the practice reminder. Not written to disk, so the next
/// cold start asks again.
final intakeReminderSnoozeProvider =
    NotifierProvider<IntakeReminderSnooze, bool>(IntakeReminderSnooze.new);

final class IntakeReminderSnooze extends Notifier<bool> {
  IntakeReminderSnooze({this.initiallySnoozed = false});

  final bool initiallySnoozed;

  @override
  bool build() => initiallySnoozed;

  void snooze() => state = true;
}
