import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

import '../application/intake_controller.dart';
import '../application/intake_launch.dart';
import '../domain/intake_trend.dart';
import 'intake_fields.dart';
import 'intake_screen.dart';

enum IntakeReminderTrigger { exercise, coach }

/// Asks once per app session, before a planet exercise or a coach scene,
/// when the intake is not finished. Returns true only for "Do it now".
abstract final class IntakeReminder {
  static Future<bool> maybeShow(
    BuildContext context,
    WidgetRef ref,
    IntakeReminderTrigger trigger,
  ) async {
    assert(
      trigger == IntakeReminderTrigger.exercise ||
          trigger == IntakeReminderTrigger.coach,
    );
    if (ref.read(intakeReminderSnoozeProvider)) return false;
    final completed = await _completed(ref);
    if (!context.mounted) return false;
    if (intakeReminderGate(completed: completed, snoozed: false) !=
        IntakeReminderGate.show) {
      return false;
    }
    final now = await showDialog<bool>(
      context: context,
      builder: (context) => const _ReminderDialog(),
    );
    if (!context.mounted) return false;
    if (now == true) return true;
    ref.read(intakeReminderSnoozeProvider.notifier).snooze();
    return false;
  }

  static Future<bool> _completed(WidgetRef ref) async {
    final current = ref.read(intakeSnapshotProvider);
    if (current.hasValue) return current.requireValue.completed;
    try {
      return (await ref.read(intakeSnapshotProvider.future)).completed;
    } catch (_) {
      return true;
    }
  }
}

class _ReminderDialog extends StatelessWidget {
  const _ReminderDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return Dialog(
      child: Padding(
        padding: EdgeInsets.all(tokens.space5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.intakeReminderTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            SizedBox(height: tokens.space2),
            Text(l10n.intakeReminderBody),
            SizedBox(height: tokens.space4),
            FilledButton(
              key: const ValueKey('intake-reminder-now'),
              style: intakeFilledStyle(),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.intakeReminderNow),
            ),
            SizedBox(height: tokens.space2),
            OutlinedButton(
              key: const ValueKey('intake-reminder-later'),
              style: intakeOutlinedStyle(),
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.intakeReminderLater),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pushes the intake after a "now" answer. Callers use this so the dialog
/// and the route stay together.
Future<bool> openIntakeIfReminderAccepts(
  BuildContext context,
  WidgetRef ref,
  IntakeReminderTrigger trigger,
) async {
  final accepted = await IntakeReminder.maybeShow(context, ref, trigger);
  if (!accepted || !context.mounted) return false;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => const IntakeScreen(initialView: IntakeView.flow),
    ),
  );
  return true;
}
