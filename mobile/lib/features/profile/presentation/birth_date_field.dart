import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';

import '../domain/birth_date.dart';

/// Full day, month and year. Typing and the calendar write the same field.
class BirthDateField extends StatelessWidget {
  const BirthDateField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.fieldKey,
    this.calendarKey,
  });

  final TextEditingController controller;
  final VoidCallback onChanged;
  final VoidCallback? onSubmitted;
  final bool enabled;
  final Key? fieldKey;
  final Key? calendarKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final parsed = parseBirthDate(controller.text);
    return TextField(
      key: fieldKey,
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.datetime,
      textInputAction: TextInputAction.done,
      onChanged: (_) => onChanged(),
      onSubmitted: (_) => onSubmitted?.call(),
      decoration: InputDecoration(
        labelText: l10n.profileBirthLabel,
        hintText: '18.12.1998',
        helperText: l10n.profileBirthHelper,
        helperMaxLines: 3,
        errorText: parsed.kind == BirthDateKind.invalid
            ? l10n.profileBirthInvalid
            : null,
        errorMaxLines: 3,
        suffixIcon: IconButton(
          key: calendarKey,
          tooltip: l10n.profileBirthCalendar,
          onPressed: enabled ? () => _pick(context) : null,
          icon: const Icon(Icons.calendar_month_rounded),
        ),
      ),
    );
  }

  Future<void> _pick(BuildContext context) async {
    final today = DateTime.now();
    final current = parseBirthDate(controller.text);
    final first = earliestBirthDate(today);
    final last = latestBirthDate(today);
    var initial =
        current.date ?? DateTime(today.year - 30, today.month, today.day);
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
      initialEntryMode: DatePickerEntryMode.input,
      helpText: context.l10n.profileBirthLabel,
      cancelText: context.l10n.commonCancel,
      confirmText: context.l10n.commonSave,
    );
    if (picked == null) return;
    controller.text = formatBirthDateInput(picked);
    onChanged();
  }
}
