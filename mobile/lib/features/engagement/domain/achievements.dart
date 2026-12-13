import 'package:flutter/foundation.dart';
import 'package:soz_pratik/features/journey/domain/exercise_spec.dart';
import 'package:soz_pratik/features/journey/domain/journey_models.dart';
import 'package:soz_pratik/features/journey/domain/journey_progress.dart';
import 'package:soz_pratik/features/progress/domain/practice_progress.dart';

import 'calendar_day.dart';
import 'streak.dart';

/// Badges tied to practice that matters, in the order they are shown.
enum AchievementId {
  firstSession,
  firstRecording,
  firstRealWorld,
  weekStreak,
  monthStreak,
  firstGalaxy,
  threeGalaxies,
  halfwayJourney,
  firstCoach,
  firstThought,
  voluntaryReps,
  tenSessions,
  hourOfPractice,
  comeback,
  threeStars,
}

const achievementWeekDays = 7;
const achievementMonthDays = 30;
const achievementGalaxySet = 3;
const achievementSessionGoal = 10;
const achievementHourMinutes = 60;
const achievementVoluntaryGoal = 10;

/// Facts the badge rules read. Journey fields stay at zero until a catalog
/// is available, so a loading map never invents a galaxy badge.
@immutable
final class AchievementFacts {
  const AchievementFacts({
    required this.exerciseCompletions,
    required this.hasRecording,
    required this.coachSessions,
    required this.thoughtRecords,
    required this.ladderStepsDone,
    required this.voluntaryReps,
    required this.totalMinutes,
    required this.bestStreak,
    required this.cameBack,
    required this.galaxiesCompleted,
    required this.completedLevels,
    required this.totalLevels,
    required this.hasThreeStars,
  });

  final int exerciseCompletions;
  final bool hasRecording;
  final int coachSessions;
  final int thoughtRecords;
  final int ladderStepsDone;
  final int voluntaryReps;
  final int totalMinutes;
  final int bestStreak;
  final bool cameBack;
  final int galaxiesCompleted;
  final int completedLevels;
  final int totalLevels;
  final bool hasThreeStars;
}

AchievementFacts achievementFacts({
  required PracticeProgress progress,
  required DateTime now,
  JourneyCatalog? catalog,
  int thoughtRecords = 0,
  int ladderStepsDone = 0,
}) {
  final streak = evaluateStreak(
    progress.entries.map((entry) => entry.completedAt),
    now,
  );
  final journey = catalog == null
      ? null
      : JourneyProgress.compute(catalog, progress.exerciseCounts);
  return AchievementFacts(
    exerciseCompletions: progress.entries
        .where((entry) => entry.kind == PracticeKind.exercise)
        .length,
    hasRecording: _hasRecording(progress, catalog),
    coachSessions: progress.entries
        .where((entry) => entry.kind == PracticeKind.coach)
        .length,
    thoughtRecords: thoughtRecords,
    ladderStepsDone: ladderStepsDone,
    voluntaryReps: catalog == null
        ? 0
        : voluntaryRepCount(catalog, progress.exerciseCounts),
    totalMinutes: progress.totalMinutes,
    bestStreak: streak.bestDays,
    cameBack: _cameBack(progress.entries.map((entry) => entry.completedAt)),
    galaxiesCompleted: journey == null || catalog == null
        ? 0
        : catalog.galaxies.where((galaxy) => _complete(journey, galaxy)).length,
    completedLevels: journey?.completedLevels ?? 0,
    totalLevels: catalog?.levels.length ?? 0,
    hasThreeStars:
        journey != null &&
        (catalog?.levels.any((level) => journey.of(level).stars >= 3) ?? false),
  );
}

Set<AchievementId> evaluateAchievements(AchievementFacts facts) => {
  if (facts.exerciseCompletions >= 1) AchievementId.firstSession,
  if (facts.hasRecording) AchievementId.firstRecording,
  if (facts.ladderStepsDone >= 1) AchievementId.firstRealWorld,
  if (facts.bestStreak >= achievementWeekDays) AchievementId.weekStreak,
  if (facts.bestStreak >= achievementMonthDays) AchievementId.monthStreak,
  if (facts.galaxiesCompleted >= 1) AchievementId.firstGalaxy,
  if (facts.galaxiesCompleted >= achievementGalaxySet)
    AchievementId.threeGalaxies,
  if (facts.totalLevels > 0 && facts.completedLevels * 2 >= facts.totalLevels)
    AchievementId.halfwayJourney,
  if (facts.coachSessions >= 1) AchievementId.firstCoach,
  if (facts.thoughtRecords >= 1) AchievementId.firstThought,
  if (facts.voluntaryReps >= achievementVoluntaryGoal)
    AchievementId.voluntaryReps,
  if (facts.exerciseCompletions >= achievementSessionGoal)
    AchievementId.tenSessions,
  if (facts.totalMinutes >= achievementHourMinutes)
    AchievementId.hourOfPractice,
  if (facts.cameBack) AchievementId.comeback,
  if (facts.hasThreeStars) AchievementId.threeStars,
};

/// Reps inside one completion. Videos and other kinds are demonstrations, so
/// they count as zero. A technique item is one rep; a reading counts about
/// one rep per ten words, which is how the exercise asks people to place
/// voluntary stutters.
int voluntaryRepsPerCompletion(JourneyExercise exercise) {
  if (!exercise.id.toLowerCase().contains('voluntary')) return 0;
  return switch (exercise.spec) {
    TechniqueSpec(:final items) => items.isEmpty ? 1 : items.length,
    ReadingSpec(:final text) => _readingReps(text.en),
    _ => 0,
  };
}

int voluntaryRepCount(JourneyCatalog catalog, Map<String, int> counts) {
  var total = 0;
  for (final exercise in catalog.exercises) {
    final reps = voluntaryRepsPerCompletion(exercise);
    if (reps == 0) continue;
    total += reps * (counts[exercise.id] ?? 0);
  }
  return total;
}

bool exerciseRecordsSpeech(JourneyExercise exercise) => switch (exercise.spec) {
  SelfRatingSpec(:final record) => record,
  ReadingSpec(:final record) => record,
  TechniqueSpec(:final record) => record,
  _ => false,
};

bool _hasRecording(PracticeProgress progress, JourneyCatalog? catalog) {
  for (final entry in progress.entries) {
    if (entry.kind == PracticeKind.recording) return true;
    if (catalog == null || entry.kind != PracticeKind.exercise) continue;
    final exercise = catalog.exercise(entry.activityId);
    if (exercise != null && exerciseRecordsSpeech(exercise)) return true;
  }
  return false;
}

/// True once practice resumes after a gap of [welcomeBackAfterDays] or more.
bool _cameBack(Iterable<DateTime> instants) {
  final days = instants.map(CalendarDay.of).toSet().toList()..sort();
  for (var i = 1; i < days.length; i++) {
    if (days[i].differenceDays(days[i - 1]) >= welcomeBackAfterDays) {
      return true;
    }
  }
  return false;
}

bool _complete(JourneyProgress progress, JourneyGalaxy galaxy) {
  if (galaxy.levels.isEmpty) return false;
  return galaxy.levels.every(
    (level) => progress.of(level).status == LevelStatus.completed,
  );
}

int _readingReps(String text) {
  final words = text.split(RegExp(r'\s+')).where((word) => word.isNotEmpty);
  final reps = words.length ~/ 10;
  return reps < 1 ? 1 : reps;
}
