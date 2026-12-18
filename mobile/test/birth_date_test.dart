import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/features/profile/domain/birth_date.dart';

void main() {
  final today = DateTime(2026, 12, 18);

  test('typing gains dots without a second field', () {
    expect(maskBirthDateTyping('1812'), '18.12');
    expect(maskBirthDateTyping('18121998'), '18.12.1998');
    expect(maskBirthDateTyping('18.12.1998'), '18.12.1998');
    expect(maskBirthDateTyping('181219981'), '18.12.1998');
  });

  test('reads a full day, month and year', () {
    final spoken = parseBirthDate('18.12.1992', today: today);
    final slashed = parseBirthDate('18/12/1992', today: today);
    final iso = parseBirthDate('1992-12-18', today: today);

    expect(spoken.kind, BirthDateKind.ready);
    expect(spoken.date, DateTime(1992, 12, 18));
    expect(slashed.date, spoken.date);
    expect(iso.date, spoken.date);
    expect(ageInYears(spoken.date!, today), 34);
    expect(formatBirthDateInput(spoken.date!), '18.12.1992');
    expect(formatBirthDateIso(spoken.date!), '1992-12-18');
  });

  test('counts the birthday that has not happened yet', () {
    expect(ageInYears(DateTime(1992, 12, 19), today), 33);
  });

  test('empty is optional and a partial date is still being typed', () {
    expect(parseBirthDate('  ', today: today).kind, BirthDateKind.empty);
    expect(parseBirthDate('18.12', today: today).kind, BirthDateKind.typing);
    expect(parseBirthDate('18.12', today: today).blocksContinue, isTrue);
  });

  test('rejects dates that are not real or outside 13 to 120', () {
    expect(
      parseBirthDate('31.02.2000', today: today).kind,
      BirthDateKind.invalid,
    );
    expect(
      parseBirthDate('18.12.2020', today: today).kind,
      BirthDateKind.invalid,
    );
    expect(
      parseBirthDate('18.12.1900', today: today).kind,
      BirthDateKind.invalid,
    );
    expect(
      parseBirthDate('not-a-date', today: today).kind,
      BirthDateKind.invalid,
    );
    expect(
      parseBirthDate('29.02.2000', today: today).date,
      DateTime(2000, 2, 29),
    );
  });
}
