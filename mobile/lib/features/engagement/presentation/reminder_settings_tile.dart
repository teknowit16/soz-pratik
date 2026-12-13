import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';

import '../application/engagement_controller.dart';
import '../domain/engagement_memory.dart';

/// Opt-in daily reminder: a switch and a time. Nothing is scheduled while off.
class ReminderSettingsTile extends ConsumerStatefulWidget {
  const ReminderSettingsTile({super.key});

  @override
  ConsumerState<ReminderSettingsTile> createState() =>
      _ReminderSettingsTileState();
}

class _ReminderSettingsTileState extends ConsumerState<ReminderSettingsTile> {
  bool _saving = false;

  Future<void> _save({required bool enabled, int? minutes}) async {
    final l10n = context.l10n;
    setState(() => _saving = true);
    try {
      await ref
          .read(engagementControllerProvider.notifier)
          .setReminder(
            enabled: enabled,
            minutesFromMidnight: minutes,
            title: l10n.engagementNotifyTitle,
            body: l10n.engagementNotifyBody,
          );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.engagementReminderSaveError)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickTime(int minutes) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    if (picked == null || !mounted) return;
    await _save(enabled: true, minutes: picked.hour * 60 + picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final state = ref.watch(engagementControllerProvider);
    final memory = state.asData?.value.memory;
    final enabled = memory?.reminderEnabled ?? false;
    final minutes =
        memory?.reminderMinutes ?? EngagementMemory.defaultReminderMinutes;
    final time = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
    return SozCard(
      key: const ValueKey('engagement-reminder'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ExcludeSemantics(
                child: Icon(
                  Icons.notifications_none_rounded,
                  color: SozPalette.violet,
                ),
              ),
              SizedBox(width: tokens.space2),
              Expanded(
                child: Text(
                  l10n.engagementReminderHeading,
                  style: text.titleMedium,
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.space2),
          Text(l10n.engagementReminderBody),
          if (state.hasError) ...[
            SizedBox(height: tokens.space2),
            Text(l10n.engagementPlanError),
            TextButton(
              onPressed: () => ref.invalidate(engagementControllerProvider),
              child: Text(l10n.engagementPlanRetry),
            ),
          ] else ...[
            SizedBox(height: tokens.space2),
            Semantics(
              toggled: enabled,
              child: SwitchListTile(
                key: const ValueKey('engagement-reminder-switch'),
                contentPadding: EdgeInsets.zero,
                value: enabled,
                onChanged: _saving || memory == null
                    ? null
                    : (value) => _save(enabled: value),
                title: Text(l10n.engagementReminderSwitch),
              ),
            ),
            if (enabled) ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  key: const ValueKey('engagement-reminder-time'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: _saving ? null : () => _pickTime(minutes),
                  child: Text(
                    l10n.engagementReminderTime(time.format(context)),
                  ),
                ),
              ),
              if (memory != null && !memory.notificationsGranted) ...[
                SizedBox(height: tokens.space2),
                Text(
                  l10n.engagementReminderFallback,
                  style: text.bodySmall?.copyWith(color: SozPalette.muted),
                ),
              ],
            ],
          ],
        ],
      ),
    );
  }
}
