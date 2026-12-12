class PracticeEntry {
  const PracticeEntry({
    this.lessonId,
    required this.title,
    required this.minutes,
    required this.completedAt,
  });

  final String? lessonId;
  final String title;
  final int minutes;
  final DateTime completedAt;
}

class PracticeProgress {
  const PracticeProgress({this.entries = const [], this.weeklyTarget = 20});

  static const targets = [10, 15, 20, 30];

  final List<PracticeEntry> entries;
  final int weeklyTarget;

  Set<String> get completedLessonIds =>
      entries.map((entry) => entry.lessonId).whereType<String>().toSet();

  int weeklyMinutes(DateTime now) {
    final today = now.toLocal();
    final start = _offsetDay(today, DateTime.monday - today.weekday);
    final end = _offsetDay(start, DateTime.daysPerWeek);
    return entries.fold(0, (total, entry) {
      final date = entry.completedAt.toLocal();
      return !date.isBefore(start) && date.isBefore(end)
          ? total + entry.minutes
          : total;
    });
  }

  int streakDays(DateTime now) {
    final today = _offsetDay(now.toLocal(), 0);
    final days = entries
        .map((entry) => _offsetDay(entry.completedAt.toLocal(), 0))
        .toSet();
    var day = days.contains(today) ? today : _offsetDay(today, -1);
    var count = 0;
    while (days.contains(day)) {
      count += 1;
      day = _offsetDay(day, -1);
    }
    return count;
  }

  static DateTime _offsetDay(DateTime from, int offset) =>
      DateTime(from.year, from.month, from.day + offset);
}

abstract interface class ProgressRepository {
  Future<PracticeProgress> load();
  Future<PracticeProgress> add(PracticeEntry entry);
  Future<PracticeProgress> setWeeklyTarget(int minutes);
}
