import 'intake_scores.dart';

/// How the latest Camperdown rating compares with the previous rated test.
/// A lower number is an easier week.
enum IntakeTrend { empty, unrated, first, easier, same, harder }

IntakeTrend intakeSeverityTrend(Iterable<int?> severitiesOldestFirst) {
  final values = severitiesOldestFirst.toList();
  if (values.isEmpty) return IntakeTrend.empty;
  final latest = values.last;
  if (latest == null) return IntakeTrend.unrated;
  int? previous;
  for (var index = values.length - 2; index >= 0; index--) {
    previous = values[index];
    if (previous != null) break;
    previous = null;
  }
  if (previous == null) return IntakeTrend.first;
  final delta = latest - previous;
  if (delta <= -1) return IntakeTrend.easier;
  if (delta >= 1) return IntakeTrend.harder;
  return IntakeTrend.same;
}

/// Whether the reminder may appear. Completed intake hides it; "Later"
/// hides it only until the app process ends.
enum IntakeReminderGate { show, completed, snoozed }

IntakeReminderGate intakeReminderGate({
  required bool completed,
  required bool snoozed,
}) {
  if (completed) return IntakeReminderGate.completed;
  if (snoozed) return IntakeReminderGate.snoozed;
  return IntakeReminderGate.show;
}
