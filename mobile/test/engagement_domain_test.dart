import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/core/l10n/localized_text.dart';
import 'package:soz_pratik/features/engagement/domain/achievements.dart';
import 'package:soz_pratik/features/engagement/domain/calendar_day.dart';
import 'package:soz_pratik/features/engagement/domain/engagement_memory.dart';
import 'package:soz_pratik/features/engagement/domain/engagement_view.dart';
import 'package:soz_pratik/features/engagement/domain/ranks.dart';
import 'package:soz_pratik/features/engagement/domain/streak.dart';
import 'package:soz_pratik/features/engagement/domain/today_plan.dart';
import 'package:soz_pratik/features/engagement/domain/weekly_recap.dart';
import 'package:soz_pratik/features/journey/domain/exercise_spec.dart';
import 'package:soz_pratik/features/journey/domain/journey_models.dart';
import 'package:soz_pratik/features/progress/domain/practice_progress.dart';

import 'support/journey_map_fixture.dart';

void main() {
  final monday = DateTime(2026, 6, 15, 18);

  setUp(() {
    expect(
      monday.weekday,
      DateTime.monday,
      reason: 'fixture week starts Monday',
    );
  });

  group('CalendarDay', () {
    test('ignores the clock and steps across month ends', () {
      final last = CalendarDay.of(DateTime(2026, 1, 31, 23, 30));
      expect(last.addDays(1), const CalendarDay(2026, 2, 1));
      expect(const CalendarDay(2026, 2, 1).differenceDays(last), 1);
      expect(last.iso, '2026-01-31');
      expect(CalendarDay.parse('2026-01-31'), last);
    });

    test('rejects a date that is not yyyy-MM-dd', () {
      expect(() => CalendarDay.parse('15.06.2026'), throwsFormatException);
    });
  });

  group('evaluateStreak', () {
    test('an empty history is a fresh start, not a broken one', () {
      final streak = evaluateStreak(const [], monday);
      expect(streak.days, 0);
      expect(streak.bestDays, 0);
      expect(streak.lastPractice, isNull);
      expect(streak.welcomesBack, isFalse);
      expect(streak.gentleRestart, isFalse);
      expect(streak.freezeBalance, 0);
    });

    test('today counts, and two sessions on the same day are one day', () {
      final streak = evaluateStreak([
        DateTime(2026, 6, 15, 9),
        DateTime(2026, 6, 15, 21),
      ], monday);
      expect(streak.days, 1);
      expect(streak.practicedToday, isTrue);
      expect(streak.daysSincePractice, 0);
      expect(streak.freezeBalance, 0);
    });

    test('a streak stays alive through yesterday', () {
      final streak = evaluateStreak([
        DateTime(2026, 6, 13, 10),
        DateTime(2026, 6, 14, 10),
      ], monday);
      expect(streak.days, 2);
      expect(streak.practicedToday, isFalse);
      expect(streak.daysSincePractice, 1);
      expect(streak.gentleRestart, isFalse);
      expect(streak.welcomesBack, isFalse);
    });

    test('one missed day without a freeze ends the run kindly', () {
      final streak = evaluateStreak([DateTime(2026, 6, 13, 10)], monday);
      expect(streak.days, 0);
      expect(streak.bestDays, 1);
      expect(streak.daysSincePractice, 2);
      expect(streak.gentleRestart, isTrue);
      expect(streak.welcomesBack, isFalse);
      expect(streak.freezeSavedYesterday, isFalse);
    });

    test('three days away is a welcome back, not a scolding', () {
      final streak = evaluateStreak([DateTime(2026, 6, 12, 10)], monday);
      expect(streak.daysSincePractice, 3);
      expect(streak.welcomesBack, isTrue);
      expect(streak.gentleRestart, isTrue);
      expect(streak.days, 0);
    });

    test('seven practised days earn one freeze and fourteen earn two', () {
      final seven = evaluateStreak(_runEnding(monday, 7), monday);
      expect(seven.days, 7);
      expect(seven.freezeBalance, 1);

      final fourteen = evaluateStreak(_runEnding(monday, 14), monday);
      expect(fourteen.days, 14);
      expect(fourteen.freezeBalance, streakFreezeBankMax);

      final twentyOne = evaluateStreak(_runEnding(monday, 21), monday);
      expect(twentyOne.freezeBalance, streakFreezeBankMax);
      expect(twentyOne.bestDays, 21);
    });

    test('a freeze covers yesterday and keeps the seven-day run', () {
      final days = _runEnding(DateTime(2026, 6, 13, 12), 7);
      final streak = evaluateStreak(days, monday);
      expect(streak.freezeSavedYesterday, isTrue);
      expect(streak.days, 7);
      expect(streak.freezeBalance, 0);
      expect(streak.practicedToday, isFalse);
      expect(streak.welcomesBack, isFalse);
      expect(streak.gentleRestart, isFalse);
    });

    test('six days cannot buy a freeze, so yesterday breaks the run', () {
      final days = _runEnding(DateTime(2026, 6, 13, 12), 6);
      final streak = evaluateStreak(days, monday);
      expect(streak.days, 0);
      expect(streak.freezeBalance, 0);
      expect(streak.freezeSavedYesterday, isFalse);
      expect(streak.gentleRestart, isTrue);
    });

    test('two missed days break the run even when two freezes are banked', () {
      final days = _runEnding(DateTime(2026, 6, 12, 12), 14);
      final streak = evaluateStreak(days, monday);
      expect(streak.days, 0);
      expect(streak.bestDays, 14);
      expect(streak.freezeBalance, streakFreezeBankMax);
      expect(streak.freezeSavedYesterday, isFalse);
      expect(streak.welcomesBack, isTrue);
    });

    test('a spent freeze makes room for the next seventh day', () {
      final practiced = [
        ..._runEnding(DateTime(2026, 6, 21, 12), 21),
        DateTime(2026, 6, 23, 12),
      ];
      final streak = evaluateStreak(practiced, DateTime(2026, 6, 23, 18));
      expect(streak.days, 22);
      expect(streak.freezeBalance, streakFreezeBankMax);
      expect(streak.practicedToday, isTrue);
    });

    test('practice dated after today is ignored', () {
      final streak = evaluateStreak([DateTime(2026, 6, 16, 9)], monday);
      expect(streak.lastPractice, isNull);
    });

    test('the best run survives after a later short one', () {
      final streak = evaluateStreak([
        ..._runEnding(DateTime(2026, 6, 10, 12), 8),
        DateTime(2026, 6, 14, 12),
        DateTime(2026, 6, 15, 12),
      ], monday);
      expect(streak.bestDays, 8);
      expect(streak.days, 2);
    });
  });

  group('ranks', () {
    test('thresholds pick the highest rank the XP has reached', () {
      expect(ExplorerRank.forXp(0), ExplorerRank.stardust);
      expect(ExplorerRank.forXp(39), ExplorerRank.stardust);
      expect(ExplorerRank.forXp(40), ExplorerRank.observer);
      expect(ExplorerRank.forXp(3999), ExplorerRank.constellation);
      expect(ExplorerRank.forXp(4000), ExplorerRank.lightyear);
      expect(ExplorerRank.forXp(-5), ExplorerRank.stardust);
    });

    test('progress fills the span and stops at the top rank', () {
      final mid = RankProgress(80);
      expect(mid.rank, ExplorerRank.observer);
      expect(mid.next, ExplorerRank.scout);
      expect(mid.fraction, 0.5);
      expect(mid.xpRemaining, 40);

      final top = RankProgress(4500);
      expect(top.rank, ExplorerRank.lightyear);
      expect(top.next, isNull);
      expect(top.fraction, 1);
      expect(top.xpRemaining, isNull);
    });
  });

  group('achievements', () {
    test('nothing unlocks on an empty journal', () {
      expect(
        evaluateAchievements(
          achievementFacts(progress: PracticeProgress(), now: monday),
        ),
        isEmpty,
      );
    });

    test('each badge follows its own practice, not a level count', () {
      final progress = PracticeProgress(
        entries: [
          _exercise(monday, id: 'a', minutes: 60, xp: 10),
          for (var i = 0; i < 9; i++)
            _exercise(
              monday.subtract(Duration(hours: i + 1)),
              id: 'session-$i',
            ),
          _entry(monday, kind: PracticeKind.coach, id: 'cafe'),
          _entry(
            DateTime(2026, 6, 1),
            kind: PracticeKind.recording,
            id: 'take',
          ),
        ],
      );
      final unlocked = evaluateAchievements(
        achievementFacts(
          progress: progress,
          now: monday,
          thoughtRecords: 1,
          ladderStepsDone: 1,
        ),
      );
      expect(unlocked, contains(AchievementId.firstSession));
      expect(unlocked, contains(AchievementId.tenSessions));
      expect(unlocked, contains(AchievementId.hourOfPractice));
      expect(unlocked, contains(AchievementId.firstCoach));
      expect(unlocked, contains(AchievementId.firstRecording));
      expect(unlocked, contains(AchievementId.firstThought));
      expect(unlocked, contains(AchievementId.firstRealWorld));
      expect(unlocked, isNot(contains(AchievementId.weekStreak)));
      expect(unlocked, isNot(contains(AchievementId.firstGalaxy)));
    });

    test('a recorded journey exercise counts as the first recording', () {
      final catalog = _catalog([
        _level('lv', 1, [
          _exerciseSpec(
            'rate-me',
            SelfRatingSpec(prompt: _text('Puan'), record: true),
          ),
        ]),
      ]);
      final unlocked = evaluateAchievements(
        achievementFacts(
          progress: PracticeProgress(
            entries: [_exercise(monday, id: 'rate-me', levelId: 'lv')],
          ),
          now: monday,
          catalog: catalog,
        ),
      );
      expect(unlocked, contains(AchievementId.firstRecording));
    });

    test('legacy minutes do not pretend to be a finished exercise', () {
      final unlocked = evaluateAchievements(
        achievementFacts(
          progress: PracticeProgress(
            entries: [_entry(monday, kind: PracticeKind.legacy, id: 'old')],
          ),
          now: monday,
        ),
      );
      expect(unlocked, isNot(contains(AchievementId.firstSession)));
    });

    test('coming back after three days earns the comeback badge', () {
      final back = evaluateAchievements(
        achievementFacts(
          progress: PracticeProgress(
            entries: [_exercise(monday), _exercise(DateTime(2026, 6, 12, 9))],
          ),
          now: monday,
        ),
      );
      expect(back, contains(AchievementId.comeback));

      final shortGap = evaluateAchievements(
        achievementFacts(
          progress: PracticeProgress(
            entries: [_exercise(monday), _exercise(DateTime(2026, 6, 13, 9))],
          ),
          now: monday,
        ),
      );
      expect(shortGap, isNot(contains(AchievementId.comeback)));
    });

    test('galaxy and halfway badges follow the catalog that was loaded', () {
      final three = mapFixtureCatalog(galaxies: [2, 2, 2]);
      final oneGalaxy = evaluateAchievements(
        achievementFacts(
          progress: _counts(three, levels: 2),
          now: monday,
          catalog: three,
        ),
      );
      expect(oneGalaxy, contains(AchievementId.firstGalaxy));
      expect(oneGalaxy, isNot(contains(AchievementId.threeGalaxies)));

      final all = evaluateAchievements(
        achievementFacts(
          progress: _counts(three, levels: 6, passes: 3),
          now: monday,
          catalog: three,
        ),
      );
      expect(all, contains(AchievementId.threeGalaxies));
      expect(all, contains(AchievementId.threeStars));
      expect(all, contains(AchievementId.halfwayJourney));

      final five = mapFixtureCatalog(galaxies: [5]);
      final beforeHalf = evaluateAchievements(
        achievementFacts(
          progress: _counts(five, levels: 2),
          now: monday,
          catalog: five,
        ),
      );
      expect(beforeHalf, isNot(contains(AchievementId.halfwayJourney)));
      final half = evaluateAchievements(
        achievementFacts(
          progress: _counts(five, levels: 3),
          now: monday,
          catalog: five,
        ),
      );
      expect(half, contains(AchievementId.halfwayJourney));
      expect(half, isNot(contains(AchievementId.firstGalaxy)));
    });

    test(
      'voluntary reps count technique items, not the demonstration video',
      () {
        final words = List.filled(11, 'word').join(' ');
        final catalog = _catalog([
          _level('lv', 1, [
            _exerciseSpec(
              'l17-voluntary-alone',
              TechniqueSpec(
                steps: [_text('Adım')],
                items: [for (var i = 0; i < 5; i++) _text('Cümle $i')],
                record: false,
              ),
            ),
            _exerciseSpec(
              'l17-video-voluntary',
              VideoSpec(
                technique: VideoTechnique.voluntaryStuttering,
                segments: [
                  VideoSegment(
                    caption: _text('İzle'),
                    action: VideoAction.smile,
                    ms: 200,
                  ),
                ],
              ),
            ),
            _exerciseSpec(
              'l17-voluntary-reading',
              ReadingSpec(text: _text(words), record: true),
            ),
          ]),
        ]);
        expect(voluntaryRepCount(catalog, {'l17-video-voluntary': 4}), 0);
        expect(voluntaryRepCount(catalog, {'l17-voluntary-alone': 1}), 5);
        expect(voluntaryRepCount(catalog, {'l17-voluntary-reading': 1}), 1);
        final unlocked = evaluateAchievements(
          achievementFacts(
            progress: PracticeProgress(
              entries: [
                for (var i = 0; i < 2; i++)
                  _exercise(monday, id: 'l17-voluntary-alone', levelId: 'lv'),
              ],
            ),
            now: monday,
            catalog: catalog,
          ),
        );
        expect(unlocked, contains(AchievementId.voluntaryReps));
      },
    );

    test('a seven-day run and a thirty-day run unlock the streak badges', () {
      final week = evaluateAchievements(
        achievementFacts(
          progress: PracticeProgress(
            entries: [for (final at in _runEnding(monday, 7)) _exercise(at)],
          ),
          now: monday,
        ),
      );
      expect(week, contains(AchievementId.weekStreak));
      expect(week, isNot(contains(AchievementId.monthStreak)));

      final month = evaluateAchievements(
        achievementFacts(
          progress: PracticeProgress(
            entries: [
              for (final at in _runEnding(monday, 30))
                _exercise(at, minutes: 1),
            ],
          ),
          now: monday,
        ),
      );
      expect(month, contains(AchievementId.monthStreak));
    });
  });

  group('today plan', () {
    test('the daily dose is the weekly target shared across seven days', () {
      expect(dailyDoseMinutes(70), 10);
      expect(dailyDoseMinutes(30), 4);
      expect(dailyDoseMinutes(0), 1);
    });

    test('continues the open level and suggests an easy unused scenario', () {
      final catalog = mapFixtureCatalog(galaxies: [1, 1]);
      final progress = PracticeProgress(
        entries: [
          _exercise(monday, id: 'lv1-e0', levelId: 'lv1', minutes: 4),
          _entry(monday, kind: PracticeKind.coach, id: 'cafe'),
        ],
      );
      final plan = buildTodayPlan(
        progress: progress,
        now: monday,
        catalog: catalog,
      );
      expect(plan.todayMinutes, 9);
      expect(plan.dailyGoalMinutes, 10);
      expect(plan.doseMet, isFalse);
      expect(plan.next?.exerciseId, 'lv1-e1');
      expect(plan.next?.kind, NextPracticeKind.continueLevel);
      expect(plan.coachScenario, RoleplayScenario.introduction);
    });

    test('the first exercise is a start, and a finished journey replays', () {
      final catalog = mapFixtureCatalog(galaxies: [1]);
      final fresh = recommendPractice(catalog, const {});
      expect(fresh?.exerciseId, 'lv1-e0');
      expect(fresh?.kind, NextPracticeKind.start);

      final done = recommendPractice(catalog, {'lv1-e0': 2, 'lv1-e1': 5});
      expect(done?.kind, NextPracticeKind.replay);
      expect(done?.exerciseId, 'lv1-e0');
    });

    test('an empty catalog still suggests a scenario', () {
      final plan = buildTodayPlan(
        progress: PracticeProgress(),
        now: monday,
        catalog: JourneyCatalog(galaxies: const [], sources: const {}),
      );
      expect(plan.next, isNull);
      expect(plan.coachScenario, RoleplayScenario.cafe);
    });

    test('once every scenario was tried, the suggestion stays put all day', () {
      final names = RoleplayScenario.values.map((scenario) => scenario.name);
      final morning = suggestCoachScenario(names, DateTime(2026, 6, 15, 8));
      final evening = suggestCoachScenario(names, DateTime(2026, 6, 15, 23));
      expect(evening, morning);
      final epoch = DateTime.utc(
        2026,
        6,
        15,
      ).difference(DateTime.utc(1970)).inDays;
      expect(
        morning,
        RoleplayScenario.values[epoch % RoleplayScenario.values.length],
      );
    });

    test('a harder scenario waits until the easier ones have been tried', () {
      final tried = ['cafe', 'introduction', 'directions', 'freeChat'];
      expect(suggestCoachScenario(tried, monday), RoleplayScenario.doctor);
    });
  });

  group('weekly recap', () {
    test('counts this week only and notices an easier rating', () {
      final catalog = mapFixtureCatalog(galaxies: [1]);
      final progress = PracticeProgress(
        weeklyTarget: 70,
        entries: [
          _exercise(
            DateTime(2026, 6, 17, 12),
            id: 'lv1-e1',
            levelId: 'lv1',
            minutes: 6,
            rating: 3,
          ),
          _exercise(
            DateTime(2026, 6, 15, 12),
            id: 'lv1-e0',
            levelId: 'lv1',
            minutes: 4,
            rating: 6,
          ),
          _exercise(DateTime(2026, 6, 14, 12), minutes: 30, rating: 1),
        ],
      );
      final recap = weeklyRecap(
        progress: progress,
        now: DateTime(2026, 6, 17, 18),
        catalog: catalog,
      );
      expect(recap.minutes, 10);
      expect(recap.activeDays, 2);
      expect(recap.exercisesCompleted, 2);
      expect(recap.levelsFinished, 1);
      expect(recap.firstRating, 6);
      expect(recap.latestRating, 3);
      expect(recap.ratingShift, 3);
      expect(recap.suggestion, RecapSuggestion.feltEasier);
    });

    test('an empty week invites practice without counting last week', () {
      final recap = weeklyRecap(
        progress: PracticeProgress(
          entries: [_exercise(DateTime(2026, 6, 14, 12), minutes: 40)],
        ),
        now: monday,
        catalog: null,
      );
      expect(recap.minutes, 0);
      expect(recap.activeDays, 0);
      expect(recap.levelsFinished, isNull);
      expect(recap.suggestion, RecapSuggestion.openWeek);
    });

    test('suggestion priority stays kind', () {
      final harder = weeklyRecap(
        progress: PracticeProgress(
          entries: [
            _exercise(DateTime(2026, 6, 16, 12), rating: 6),
            _exercise(monday, rating: 2),
          ],
        ),
        now: DateTime(2026, 6, 16, 18),
      );
      expect(harder.firstRating, 2);
      expect(harder.latestRating, 6);
      expect(harder.suggestion, RecapSuggestion.feltHarder);
      expect(
        weeklyRecap(
          progress: PracticeProgress(
            weeklyTarget: 30,
            entries: [_exercise(monday, minutes: 30)],
          ),
          now: monday,
        ).suggestion,
        RecapSuggestion.goalReached,
      );
      expect(
        weeklyRecap(
          progress: PracticeProgress(
            entries: [_exercise(monday), _exercise(DateTime(2026, 6, 16, 12))],
          ),
          now: DateTime(2026, 6, 16, 18),
        ).suggestion,
        RecapSuggestion.tryCoach,
      );
      expect(
        weeklyRecap(
          progress: PracticeProgress(entries: [_exercise(monday)]),
          now: monday,
        ).suggestion,
        RecapSuggestion.steady,
      );
    });

    test('a level finished earlier is not counted again when replayed', () {
      final catalog = mapFixtureCatalog(galaxies: [1]);
      final progress = PracticeProgress(
        entries: [
          _exercise(DateTime(2026, 6, 15, 12), id: 'lv1-e0', levelId: 'lv1'),
          _exercise(DateTime(2026, 6, 8, 12), id: 'lv1-e0', levelId: 'lv1'),
          _exercise(DateTime(2026, 6, 8, 13), id: 'lv1-e1', levelId: 'lv1'),
        ],
      );
      expect(
        weeklyRecap(
          progress: progress,
          now: monday,
          catalog: catalog,
        ).levelsFinished,
        0,
      );
    });
  });

  group('composeEngagement', () {
    test('existing badges are not pending until a new one appears', () {
      final progress = PracticeProgress(entries: [_exercise(monday)]);
      final first = composeEngagement(
        progress: progress,
        now: monday,
        memory: EngagementMemory(),
      );
      expect(first.unlocked, contains(AchievementId.firstSession));
      expect(first.pendingCelebration, isNull);

      final seeded = first.memory.seedCelebrations(first.unlocked);
      final quiet = composeEngagement(
        progress: progress,
        now: monday,
        memory: seeded,
      );
      expect(quiet.pendingCelebration, isNull);

      final withCoach = composeEngagement(
        progress: PracticeProgress(
          entries: [
            _exercise(monday),
            _entry(monday, kind: PracticeKind.coach, id: 'cafe'),
          ],
        ),
        now: monday,
        memory: seeded,
      );
      expect(withCoach.pendingCelebration, AchievementId.firstCoach);
    });

    test('welcome back can be dismissed for this absence only', () {
      final progress = PracticeProgress(
        entries: [_exercise(DateTime(2026, 6, 12, 10))],
      );
      final open = composeEngagement(
        progress: progress,
        now: monday,
        memory: EngagementMemory(),
      );
      expect(open.showWelcome, isTrue);
      final dismissed = composeEngagement(
        progress: progress,
        now: monday,
        memory: open.memory.copyWith(
          welcomeDismissedFor: open.streak.lastPractice!.iso,
        ),
      );
      expect(dismissed.showWelcome, isFalse);
    });

    test('the in-app banner waits for the chosen time and a quiet day', () {
      final memory = EngagementMemory(
        reminderEnabled: true,
        reminderMinutes: 19 * 60,
      );
      final before = composeEngagement(
        progress: PracticeProgress(),
        now: DateTime(2026, 6, 15, 18, 59),
        memory: memory,
      );
      expect(before.showReminderBanner, isFalse);

      final after = composeEngagement(
        progress: PracticeProgress(),
        now: DateTime(2026, 6, 15, 19),
        memory: memory,
      );
      expect(after.showReminderBanner, isTrue);

      final practiced = composeEngagement(
        progress: PracticeProgress(
          entries: [_exercise(DateTime(2026, 6, 15, 20))],
        ),
        now: DateTime(2026, 6, 15, 21),
        memory: memory,
      );
      expect(practiced.showReminderBanner, isFalse);

      final notified = composeEngagement(
        progress: PracticeProgress(),
        now: DateTime(2026, 6, 15, 21),
        memory: memory.copyWith(notificationsGranted: true),
      );
      expect(notified.showReminderBanner, isFalse);

      final dismissed = composeEngagement(
        progress: PracticeProgress(),
        now: DateTime(2026, 6, 15, 21),
        memory: memory.copyWith(bannerDismissedOn: '2026-06-15'),
      );
      expect(dismissed.showReminderBanner, isFalse);
    });
  });
}

List<DateTime> _runEnding(DateTime last, int days) => [
  for (var i = days - 1; i >= 0; i--)
    DateTime(last.year, last.month, last.day - i, 12),
];

PracticeEntry _exercise(
  DateTime at, {
  String id = 'exercise',
  String? levelId,
  int minutes = 5,
  int xp = 10,
  int? rating,
}) => _entry(
  at,
  id: id,
  levelId: levelId,
  minutes: minutes,
  xp: xp,
  rating: rating,
);

PracticeEntry _entry(
  DateTime at, {
  PracticeKind kind = PracticeKind.exercise,
  String id = 'exercise',
  String? levelId,
  int minutes = 5,
  int xp = 10,
  int? rating,
}) => PracticeEntry(
  kind: kind,
  activityId: id,
  levelId: levelId,
  minutes: minutes,
  xp: xp,
  selfRating: rating,
  completedAt: at,
);

PracticeProgress _counts(
  JourneyCatalog catalog, {
  required int levels,
  int passes = 1,
}) => PracticeProgress(
  entries: entriesFor(
    catalog,
    countsCompleting(catalog, levels, passes: passes),
    day: DateTime(2026, 6, 15, 12),
  ),
);

LocalizedText _text(String value) => LocalizedText(tr: value, en: value);

JourneyExercise _exerciseSpec(String id, ExerciseSpec spec) => JourneyExercise(
  id: id,
  levelId: 'lv',
  title: _text(id),
  goal: _text('Amaç'),
  minutes: 3,
  xp: 10,
  instructions: [_text('Dene')],
  sourceIds: const [],
  spec: spec,
);

JourneyLevel _level(String id, int number, List<JourneyExercise> exercises) =>
    JourneyLevel(
      id: id,
      galaxyId: 'g',
      number: number,
      title: _text(id),
      summary: _text('Özet'),
      planet: const PlanetLook(palette: 'violet', style: PlanetStyle.rocky),
      exercises: exercises,
    );

JourneyCatalog _catalog(List<JourneyLevel> levels) => JourneyCatalog(
  galaxies: [
    JourneyGalaxy(
      id: 'g',
      number: 1,
      palette: 'violet',
      title: _text('Galaksi'),
      subtitle: _text('Alt'),
      goal: _text('Hedef'),
      levels: levels,
    ),
  ],
  sources: const {},
);
