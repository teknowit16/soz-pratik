import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';

import '../domain/birth_date.dart';
import 'birth_calendar.dart';

/// Full day, month and year. Typing inserts the dots; the button opens a calendar.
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
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      onChanged: (_) => onChanged(),
      onSubmitted: (_) => onSubmitted?.call(),
      inputFormatters: const [_BirthDateDots()],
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
          onPressed: enabled ? () => _openCalendar(context) : null,
          icon: const Icon(Icons.calendar_month_rounded),
          style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
        ),
      ),
    );
  }

  Future<void> _openCalendar(BuildContext context) async {
    final today = DateTime.now();
    final current = parseBirthDate(controller.text);
    final first = earliestBirthDate(today);
    final last = latestBirthDate(today);
    var initial =
        current.date ?? DateTime(today.year - 30, today.month, today.day);
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;
    final picked = await showBirthCalendar(
      context,
      initial: initial,
      first: first,
      last: last,
    );
    if (picked == null) return;
    final text = formatBirthDateInput(picked);
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    onChanged();
  }
}

class _BirthDateDots extends TextInputFormatter {
  const _BirthDateDots();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = maskBirthDateTyping(newValue.text);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
