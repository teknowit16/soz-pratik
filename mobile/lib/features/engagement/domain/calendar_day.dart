import 'package:flutter/foundation.dart';

/// A local calendar day, without a clock time.
///
/// Day arithmetic uses UTC date components so a 23-hour daylight-saving day
/// still counts as one day. The timezone is the device timezone: instants are
/// converted with [DateTime.toLocal] first.
@immutable
final class CalendarDay implements Comparable<CalendarDay> {
  const CalendarDay(this.year, this.month, this.day);

  factory CalendarDay.of(DateTime instant) {
    final local = instant.toLocal();
    return CalendarDay(local.year, local.month, local.day);
  }

  factory CalendarDay.parse(String iso) {
    final match = _iso.firstMatch(iso);
    if (match == null) {
      throw FormatException('Expected yyyy-MM-dd', iso);
    }
    return CalendarDay(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
  }

  static final _iso = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  final int year;
  final int month;
  final int day;

  String get iso {
    final y = year.toString().padLeft(4, '0');
    final m = month.toString().padLeft(2, '0');
    final d = day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Days since the Unix epoch, for stable rotation that ignores the clock time.
  int get epochDay =>
      DateTime.utc(year, month, day).difference(DateTime.utc(1970)).inDays;

  CalendarDay addDays(int days) {
    final shifted = DateTime.utc(year, month, day + days);
    return CalendarDay(shifted.year, shifted.month, shifted.day);
  }

  /// How many calendar days [earlier] is before this day.
  int differenceDays(CalendarDay earlier) => DateTime.utc(
    year,
    month,
    day,
  ).difference(DateTime.utc(earlier.year, earlier.month, earlier.day)).inDays;

  bool isAfter(CalendarDay other) => compareTo(other) > 0;

  @override
  int compareTo(CalendarDay other) {
    final byYear = year.compareTo(other.year);
    if (byYear != 0) return byYear;
    final byMonth = month.compareTo(other.month);
    if (byMonth != 0) return byMonth;
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      other is CalendarDay &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => iso;
}
