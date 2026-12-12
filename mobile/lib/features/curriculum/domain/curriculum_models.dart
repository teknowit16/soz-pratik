import 'exercise_model.dart';

final class TrackModel {
  TrackModel({
    required this.id,
    required this.title,
    required List<UnitModel> units,
  }) : units = List.unmodifiable(units);

  final String id;
  final String title;
  final List<UnitModel> units;
}

final class UnitModel {
  UnitModel({
    required this.id,
    required this.title,
    required List<LessonModel> lessons,
  }) : lessons = List.unmodifiable(lessons);

  final String id;
  final String title;
  final List<LessonModel> lessons;
}

final class LessonModel {
  LessonModel({
    required this.id,
    required this.title,
    required this.description,
    required this.focus,
    required this.minutes,
    required List<ExerciseModel> exercises,
    this.startsCompleted = false,
  }) : exercises = List.unmodifiable(exercises);

  final String id;
  final String title;
  final String description;
  final String focus;
  final int minutes;
  final List<ExerciseModel> exercises;
  final bool startsCompleted;
}

enum LessonStatus { completed, available, locked }

typedef CurriculumLesson = ({
  LessonModel lesson,
  TrackModel track,
  UnitModel unit,
  int level,
  int lessonNumber,
  int trackLessonCount,
});

final class CurriculumSequence {
  CurriculumSequence(List<TrackModel> tracks)
    : lessons = List.unmodifiable(_orderedLessons(tracks));

  final List<CurriculumLesson> lessons;

  static Iterable<CurriculumLesson> _orderedLessons(
    List<TrackModel> tracks,
  ) sync* {
    for (final (trackIndex, track) in tracks.indexed) {
      final total = track.units.fold<int>(
        0,
        (count, unit) => count + unit.lessons.length,
      );
      var index = 0;
      for (final unit in track.units) {
        for (final lesson in unit.lessons) {
          yield (
            lesson: lesson,
            track: track,
            unit: unit,
            level: trackIndex + 1,
            lessonNumber: ++index,
            trackLessonCount: total,
          );
        }
      }
    }
  }

  static bool isCompleted(LessonModel lesson, Set<String> completedIds) =>
      lesson.startsCompleted || completedIds.contains(lesson.id);

  Map<String, LessonStatus> statuses(Set<String> completedIds) {
    final result = <String, LessonStatus>{};
    var foundIncomplete = false;
    for (final entry in lessons) {
      final lesson = entry.lesson;
      if (isCompleted(lesson, completedIds)) {
        result[lesson.id] = LessonStatus.completed;
      } else {
        result[lesson.id] = foundIncomplete
            ? LessonStatus.locked
            : LessonStatus.available;
        foundIncomplete = true;
      }
    }
    return result;
  }

  CurriculumLesson? locate(String lessonId) =>
      lessons.where((entry) => entry.lesson.id == lessonId).firstOrNull;

  CurriculumLesson? nextAfter(String lessonId) {
    final index = lessons.indexWhere((entry) => entry.lesson.id == lessonId);
    if (index < 0 || index + 1 >= lessons.length) return null;
    return lessons[index + 1];
  }
}
