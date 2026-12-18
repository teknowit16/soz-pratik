/// Youngest and oldest birth date the profile will keep.
const minProfileAge = 13;
const maxProfileAge = 120;

enum BirthDateKind { empty, typing, invalid, ready }

/// Result of reading a birth-date field. Empty is allowed. A half-written
/// value is [BirthDateKind.typing] so the field does not flash an error.
final class BirthDateParse {
  const BirthDateParse._(this.kind, [this.date]);

  const BirthDateParse.empty() : this._(BirthDateKind.empty);

  const BirthDateParse.typing() : this._(BirthDateKind.typing);

  const BirthDateParse.invalid() : this._(BirthDateKind.invalid);

  const BirthDateParse.ready(DateTime date) : this._(BirthDateKind.ready, date);

  final BirthDateKind kind;
  final DateTime? date;

  bool get blocksContinue =>
      kind == BirthDateKind.typing || kind == BirthDateKind.invalid;
}

/// Reads `GG.AA.YYYY`, `G.A.YYYY` or `YYYY-AA-GG`. [today] decides the age.
BirthDateParse parseBirthDate(String input, {DateTime? today}) {
  final text = input.trim();
  if (text.isEmpty) return const BirthDateParse.empty();

  final iso = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(text);
  final spoken = RegExp(r'^(\d{1,2})[./](\d{1,2})[./](\d{4})$')
      .firstMatch(text);
  if (iso == null && spoken == null) {
    return RegExp(r'^[\d./-]{0,10}$').hasMatch(text)
        ? const BirthDateParse.typing()
        : const BirthDateParse.invalid();
  }

  final date = iso != null
      ? _calendarDate(
          int.parse(iso.group(1)!),
          int.parse(iso.group(2)!),
          int.parse(iso.group(3)!),
        )
      : _calendarDate(
          int.parse(spoken!.group(3)!),
          int.parse(spoken.group(2)!),
          int.parse(spoken.group(1)!),
        );
  if (date == null) return const BirthDateParse.invalid();

  final age = ageInYears(date, _dateOnly(today ?? DateTime.now()));
  if (age < minProfileAge || age > maxProfileAge) {
    return const BirthDateParse.invalid();
  }
  return BirthDateParse.ready(date);
}

/// Whole years from [birth] to [today]. Both values are treated as dates.
int ageInYears(DateTime birth, DateTime today) {
  var age = today.year - birth.year;
  final beforeBirthday =
      today.month < birth.month ||
      (today.month == birth.month && today.day < birth.day);
  if (beforeBirthday) age -= 1;
  return age;
}

/// Turns `18121998` or `18.12.1998` into `18.12.1998` while the person types.
String maskBirthDateTyping(String raw) {
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  final clipped = digits.length > 8 ? digits.substring(0, 8) : digits;
  final out = StringBuffer();
  for (var i = 0; i < clipped.length; i++) {
    if (i == 2 || i == 4) out.write('.');
    out.write(clipped[i]);
  }
  return out.toString();
}

/// `18.12.1998`, the form people type and the calendar writes back.
String formatBirthDateInput(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day.$month.${date.year}';
}

/// `1998-12-18`, the value stored in the local profile.
String formatBirthDateIso(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

DateTime earliestBirthDate(DateTime today) =>
    _subtractYears(_dateOnly(today), maxProfileAge);

DateTime latestBirthDate(DateTime today) =>
    _subtractYears(_dateOnly(today), minProfileAge);

DateTime? _calendarDate(int year, int month, int day) {
  if (month < 1 || month > 12 || day < 1) return null;
  final date = DateTime(year, month, day);
  if (date.year != year || date.month != month || date.day != day) return null;
  return date;
}

DateTime _dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime _subtractYears(DateTime from, int years) {
  final year = from.year - years;
  final lastDay = DateTime(year, from.month + 1, 0).day;
  final day = from.day > lastDay ? lastDay : from.day;
  return DateTime(year, from.month, day);
}
