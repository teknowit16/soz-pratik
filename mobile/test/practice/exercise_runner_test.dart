import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/practice/application/practice_providers.dart';
import 'package:soz_pratik/features/practice/presentation/exercise_runner_screen.dart';
import 'package:soz_pratik/features/progress/progress.dart';

import '../support/journey_fixture.dart';
import '../support/journey_map_fixture.dart';
import 'support.dart';

/// Fails the first [failures] saves, then delegates.
final class FlakyProgressRepository implements ProgressRepository {
  FlakyProgressRepository(this.inner, {this.failures = 0});

  final FakeProgressRepository inner;
  int failures;
  int attempts = 0;

  @override
  Future<PracticeProgress> load() => inner.load();

  @override
  Future<PracticeProgress> add(PracticeEntry entry) async {
    attempts++;
    if (failures > 0) {
      failures--;
      throw StateError('disk full');
    }
    return inner.add(entry);
  }

  @override
  Future<PracticeProgress> setWeeklyTarget(int minutes) =>
      inner.setWeeklyTarget(minutes);
}

/// A home page that opens the runner and records what it pops with.
class _Launcher extends StatefulWidget {
  const _Launcher({required this.exercise, required this.level});

  final JourneyExercise exercise;
  final JourneyLevel level;

  @override
  State<_Launcher> createState() => _LauncherState();
}

class _LauncherState extends State<_Launcher> {
  Object? result = 'unset';

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text('result:$result'),
      FilledButton(
        key: const ValueKey('open'),
        onPressed: () async {
          final value = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (_) => ExerciseRunnerScreen(
                exercise: widget.exercise,
                level: widget.level,
              ),
            ),
          );
          setState(() => result = value);
        },
        child: const Text('open'),
      ),
    ],
  );
}

void main() {
  late JourneyCatalog catalog;
  late JourneyLevel level;
  late JourneyExercise rating;
  late JourneyExercise learn;

  setUp(() {
    final files = fixtureJourneyFiles(
      levels: [
        [ExerciseKind.selfRating, ExerciseKind.learn],
      ],
    );
    catalog = JourneyParser.parse(index: files.index, files: files.files);
    level = catalog.levels.single;
    rating = level.exercises[0];
    learn = level.exercises[1];
  });

  Future<
    ({
      FakeClock clock,
      FlakyProgressRepository repository,
      LocalDatabase database,
    })
  >
  open(
    WidgetTester tester,
    JourneyExercise exercise, {
    Locale locale = trLocale,
    int failures = 0,
    double textScale = 1,
    Size size = const Size(390, 844),
  }) async {
    final clock = FakeClock();
    final repository = FlakyProgressRepository(
      FakeProgressRepository(),
      failures: failures,
    );
    final database = memoryDatabase();
    addTearDown(database.close);
    useNarrowScreen(tester, size: size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          journeyCatalogProvider.overrideWith((ref) async => catalog),
          progressRepositoryProvider.overrideWithValue(repository),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 13, 10)),
          exerciseClockProvider.overrideWithValue(clock),
          localDatabaseProvider.overrideWithValue(database),
        ],
        child: testApp(
          locale: locale,
          textScale: textScale,
          home: _Launcher(exercise: exercise, level: level),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tapKey(tester, 'open');
    await tester.pumpAndSettle();
    return (clock: clock, repository: repository, database: database);
  }

  Future<void> rateAndFinish(WidgetTester tester, int score) async {
    await tapKey(tester, 'rating-score-$score');
    await tapKey(tester, 'rating-submit');
    await tester.pumpAndSettle();
  }

  for (final locale in [trLocale, enLocale]) {
    final tr = locale == trLocale;
    group('runner (${locale.languageCode})', () {
      testWidgets('intro, play, save once, continue pops true', (tester) async {
        final env = await open(tester, rating, locale: locale);
        expect(find.byKey(const ValueKey('runner-start')), findsOneWidget);
        expect(find.byKey(const ValueKey('runner-sources')), findsOneWidget);
        expect(find.text(tr ? 'Nasıl yapılır' : 'How to do it'), findsOne);

        await tapKey(tester, 'runner-start');
        await tester.pumpAndSettle();
        env.clock.advance(const Duration(minutes: 3));
        await rateAndFinish(tester, 3);

        expect(env.repository.attempts, 1);
        expect(env.repository.inner.progress.entries, hasLength(1));
        final entry = env.repository.inner.progress.entries.single;
        expect(entry.activityId, rating.id);
        expect(entry.selfRating, 3);
        expect(entry.minutes, 3);
        expect(
          find.byKey(const ValueKey('runner-rating-summary')),
          findsOneWidget,
        );
        expect(find.text(tr ? 'Kaydediliyor…' : 'Saving…'), findsNothing);
        expect(
          find.text(tr ? 'İlerlemen kaydedildi' : 'Your progress is saved'),
          findsOneWidget,
        );

        await tapKey(tester, 'runner-continue');
        await tester.pumpAndSettle();
        expect(find.text('result:true'), findsOneWidget);
        expect(env.repository.attempts, 1);
      });

      testWidgets('closing during play asks first and can stay or leave', (
        tester,
      ) async {
        final env = await open(tester, rating, locale: locale);
        await tapKey(tester, 'runner-start');
        await tester.pumpAndSettle();

        await tapKey(tester, 'runner-close');
        await tester.pumpAndSettle();
        expect(
          find.text(tr ? 'Egzersizden çıkılsın mı?' : 'Leave this exercise?'),
          findsOneWidget,
        );
        await tapKey(tester, 'runner-stay');
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('rating-submit')), findsOneWidget);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('runner-leave')), findsOneWidget);
        await tapKey(tester, 'runner-leave');
        await tester.pumpAndSettle();
        expect(find.text('result:null'), findsOneWidget);
        expect(env.repository.attempts, 0);
      });

      testWidgets('leaving from the intro needs no confirmation', (
        tester,
      ) async {
        await open(tester, rating, locale: locale);
        await tapKey(tester, 'runner-close');
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('runner-leave')), findsNothing);
        expect(find.text('result:null'), findsOneWidget);
      });

      testWidgets('a failed save keeps the result and retries once', (
        tester,
      ) async {
        final env = await open(tester, rating, locale: locale, failures: 1);
        await tapKey(tester, 'runner-start');
        await tester.pumpAndSettle();
        await rateAndFinish(tester, 5);

        expect(env.repository.attempts, 1);
        expect(env.repository.inner.progress.entries, isEmpty);
        expect(find.byKey(const ValueKey('runner-save-error')), findsOneWidget);
        expect(find.byKey(const ValueKey('runner-continue')), findsNothing);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(
          find.text(tr ? 'Sonuç henüz kaydedilmedi' : 'Result not saved yet'),
          findsOneWidget,
        );
        await tapKey(tester, 'runner-stay');
        await tester.pumpAndSettle();

        await tapKey(tester, 'runner-retry');
        await tester.pumpAndSettle();
        expect(env.repository.attempts, 2);
        expect(env.repository.inner.progress.entries, hasLength(1));
        expect(env.repository.inner.progress.entries.single.selfRating, 5);
        expect(find.byKey(const ValueKey('runner-save-error')), findsNothing);

        await tapKey(tester, 'runner-continue');
        await tester.pumpAndSettle();
        expect(find.text('result:true'), findsOneWidget);
      });

      testWidgets('time spent in the background is not counted', (
        tester,
      ) async {
        final env = await open(tester, rating, locale: locale);
        await tapKey(tester, 'runner-start');
        await tester.pumpAndSettle();
        env.clock.advance(const Duration(minutes: 2));
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        env.clock.advance(const Duration(minutes: 30));
        for (final state in [
          AppLifecycleState.hidden,
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ]) {
          tester.binding.handleAppLifecycleStateChanged(state);
        }
        env.clock.advance(const Duration(minutes: 1));
        await rateAndFinish(tester, 2);
        expect(env.repository.inner.progress.entries.single.minutes, 3);
      });

      testWidgets('large text on a narrow phone does not overflow', (
        tester,
      ) async {
        await open(
          tester,
          learn,
          locale: locale,
          textScale: 1.3,
          size: const Size(360, 640),
        );
        expectNoFrameworkError(tester);
        await tapKey(tester, 'runner-start');
        await tester.pumpAndSettle();
        expectNoFrameworkError(tester);
      });
    });
  }

  testWidgets('the intro shows a caution banner when the exercise has one', (
    tester,
  ) async {
    final files = fixtureJourneyFiles(
      levels: [
        [ExerciseKind.selfRating, ExerciseKind.learn],
      ],
    );
    final galaxy = jsonDecode(files.files['g.json']!) as Map<String, Object?>;
    final exercises =
        ((galaxy['levels']! as List).single as Map)['exercises']! as List;
    (exercises.first as Map)['caution'] = t('Stop if dizzy');
    final cautious = JourneyParser.parse(
      index: files.index,
      files: {...files.files, 'g.json': jsonEncode(galaxy)},
    );
    catalog = cautious;
    level = cautious.levels.single;
    await open(tester, level.exercises.first);
    expect(find.byKey(const ValueKey('runner-caution')), findsOneWidget);
    expect(find.textContaining('Stop if dizzy (tr)'), findsOneWidget);
  });
}
