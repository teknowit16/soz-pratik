import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/practice/application/practice_providers.dart';
import 'package:soz_pratik/features/practice/data/local_thought_record_repository.dart';
import 'package:soz_pratik/features/practice/domain/thought_record.dart';

import '../support/journey_fixture.dart';
import 'support.dart';

bool _enabled(WidgetTester tester, String key) {
  final button = tester.widget<ButtonStyleButton>(find.byKey(ValueKey(key)));
  return button.onPressed != null;
}

Future<PlayerHarness> _pump(
  WidgetTester tester,
  ExerciseKind kind, {
  Locale locale = trLocale,
  double textScale = 1,
  bool reduceMotion = false,
  Size size = const Size(360, 760),
  LocalDatabase? database,
}) async {
  useNarrowScreen(tester, size: size);
  silenceHaptics(tester);
  final fx = fixtureExercise(kind);
  return pumpPlayer(
    tester,
    exercise: fx.exercise,
    level: fx.level,
    locale: locale,
    textScale: textScale,
    reduceMotion: reduceMotion,
    database: database,
  );
}

void main() {
  for (final locale in [trLocale, enLocale]) {
    final code = locale.languageCode;
    group('players ($code)', () {
      testWidgets('learn: cards, a missed question comes back, finish once', (
        tester,
      ) async {
        final h = await _pump(
          tester,
          ExerciseKind.learn,
          locale: locale,
          textScale: 1.3,
        );
        expect(
          find.textContaining(
            'Card ('
            '$code)',
          ),
          findsOneWidget,
        );
        await tapKey(tester, 'learn-next-card');
        await elapse(tester, const Duration(seconds: 1));
        await tapKey(tester, 'learn-next-card');
        await tester.pump();

        await tester.tap(find.text('Wrong ($code)'));
        await tester.pump();
        await tapKey(tester, 'learn-quiz-action');
        expect(find.textContaining('Because ($code)'), findsOneWidget);
        await tapKey(tester, 'learn-quiz-action');

        await tester.tap(find.text('Right ($code)'));
        await tester.pump();
        await tapKey(tester, 'learn-quiz-action');
        await tapKey(tester, 'learn-quiz-action');
        expect(h.finishCount, 0);
        await tapKey(tester, 'learn-finish');
        await tapKey(tester, 'learn-finish');
        expect(h.finishCount, 1);
        expectNoFrameworkError(tester);
      });

      testWidgets('selfRating: submit needs a score and reports it', (
        tester,
      ) async {
        final h = await _pump(tester, ExerciseKind.selfRating, locale: locale);
        expect(_enabled(tester, 'rating-submit'), isFalse);
        await tapKey(tester, 'rating-score-4');
        expect(_enabled(tester, 'rating-submit'), isTrue);
        await tapKey(tester, 'rating-score-6');
        await tapKey(tester, 'rating-submit');
        expect(h.outcomes.single.selfRating, 6);
      });

      testWidgets('breathing: runs the pattern, pause stops time', (
        tester,
      ) async {
        final h = await _pump(
          tester,
          ExerciseKind.breathing,
          locale: locale,
          textScale: 1.3,
        );
        await tapKey(tester, 'breathing-start');
        await elapse(tester, const Duration(seconds: 3));
        await tapKey(tester, 'breathing-toggle');
        expect(
          find.text(locale == trLocale ? 'Devam et' : 'Resume'),
          findsOneWidget,
        );
        await elapse(tester, const Duration(seconds: 30));
        expect(find.byKey(const ValueKey('breathing-finish')), findsNothing);
        await tapKey(tester, 'breathing-toggle');
        await elapse(tester, const Duration(seconds: 12));
        expect(find.byKey(const ValueKey('breathing-finish')), findsOneWidget);
        await tapKey(tester, 'breathing-finish');
        expect(h.finishCount, 1);
        expectNoFrameworkError(tester);
      });

      testWidgets('guided: steps advance on their own, skip works', (
        tester,
      ) async {
        final h = await _pump(tester, ExerciseKind.guided, locale: locale);
        expect(find.textContaining('Relax jaw ($code)'), findsOneWidget);
        await tapKey(tester, 'guided-skip');
        expect(find.textContaining('Relax lips ($code)'), findsOneWidget);
        await tapKey(tester, 'guided-back');
        expect(find.textContaining('Relax jaw ($code)'), findsOneWidget);
        await elapse(tester, const Duration(seconds: 9));
        expect(find.byKey(const ValueKey('guided-finish')), findsOneWidget);
        await tapKey(tester, 'guided-finish');
        expect(h.finishCount, 1);
      });

      for (final style in ['stretch', 'beat']) {
        testWidgets('pacing ($style): every item must be practised', (
          tester,
        ) async {
          useNarrowScreen(tester, size: const Size(360, 760));
          silenceHaptics(tester);
          final fx = fixtureExerciseWith(
            ExerciseKind.pacing,
            (params) => params['style'] = style,
          );
          expect((fx.exercise.spec as PacingSpec).style.name, style);
          final h = await pumpPlayer(
            tester,
            exercise: fx.exercise,
            level: fx.level,
            locale: locale,
            textScale: 1.3,
          );
          for (var i = 0; i < 3; i++) {
            expect(_enabled(tester, 'pacing-finish'), isFalse);
            await tapKey(tester, 'pacing-toggle');
            await elapse(tester, const Duration(seconds: 20));
            if (i < 2) await tapKey(tester, 'pacing-next');
          }
          expect(_enabled(tester, 'pacing-finish'), isTrue);
          await tapKey(tester, 'pacing-finish');
          expect(h.finishCount, 1);
          expectNoFrameworkError(tester);
        });
      }

      testWidgets('phrasing: guided pass unlocks finish', (tester) async {
        final h = await _pump(tester, ExerciseKind.phrasing, locale: locale);
        expect(_enabled(tester, 'phrasing-finish'), isFalse);
        await tapKey(tester, 'phrasing-toggle');
        await elapse(tester, const Duration(seconds: 20));
        expect(_enabled(tester, 'phrasing-finish'), isTrue);
        await tapKey(tester, 'phrasing-free');
        await tapKey(tester, 'phrasing-guided');
        await tapKey(tester, 'phrasing-finish');
        expect(h.finishCount, 1);
      });

      testWidgets('video: watch, speed, try every item, finish', (
        tester,
      ) async {
        final h = await _pump(
          tester,
          ExerciseKind.video,
          locale: locale,
          textScale: 1.3,
        );
        await tapKey(tester, 'video-toggle');
        await elapse(tester, const Duration(milliseconds: 1500));
        expect(find.textContaining('Start softly ($code)'), findsOneWidget);
        await elapse(tester, const Duration(seconds: 6));
        expectNoFrameworkError(tester);
        await tapKey(tester, 'video-try');
        await tester.pump(const Duration(milliseconds: 600));
        expect(_enabled(tester, 'video-finish'), isFalse);
        await tapKey(tester, 'video-try-item-0');
        expect(_enabled(tester, 'video-finish'), isTrue);
        await tapKey(tester, 'video-finish');
        expect(h.finishCount, 1);
        expectNoFrameworkError(tester);
      });

      testWidgets('video: reduce motion still plays and finishes', (
        tester,
      ) async {
        final h = await _pump(
          tester,
          ExerciseKind.video,
          locale: locale,
          reduceMotion: true,
        );
        await tapKey(tester, 'video-skip');
        await tester.pump(const Duration(seconds: 1));
        await tapKey(tester, 'video-try-item-0');
        await tapKey(tester, 'video-finish');
        expect(h.finishCount, 1);
      });
    });
  }

  group('ladder', () {
    testWidgets('build, save, survive a reload, mark done, finish', (
      tester,
    ) async {
      final database = memoryDatabase();
      addTearDown(database.close);
      final h = await _pump(tester, ExerciseKind.ladder, database: database);
      await tester.pumpAndSettle();
      expect(_enabled(tester, 'ladder-save'), isFalse);

      for (final label in ['Read alone', 'Call a friend', 'Order coffee']) {
        await tester.tap(find.text('$label (tr)'));
        await tester.pump();
      }
      final steps = find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey &&
            '${(w.key! as ValueKey).value}'.startsWith('ladder-slider-'),
      );
      expect(steps, findsNWidgets(3));
      expect(_enabled(tester, 'ladder-save'), isFalse);
      for (var i = 0; i < 3; i++) {
        final slider = steps.at(i);
        await tester.ensureVisible(slider);
        await tester.drag(slider, Offset(30.0 * (i + 1), 0));
        await tester.pump();
      }
      expect(_enabled(tester, 'ladder-save'), isTrue);
      await tapKey(tester, 'ladder-save');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('ladder-finish')), findsOneWidget);

      final saved = await container(tester)
          .read(ladderRepositoryProvider)
          .load();
      expect(saved!.steps, hasLength(3));
      final first = saved.steps.first;
      await tapKey(tester, 'ladder-done-${first.id}');
      await tester.pumpAndSettle();
      final after = await container(tester)
          .read(ladderRepositoryProvider)
          .load();
      expect(after!.steps.first.done, isTrue);

      await database.clear();
      expect(
        await container(tester).read(ladderRepositoryProvider).load(),
        isNull,
      );

      await tapKey(tester, 'ladder-finish');
      expect(h.finishCount, 1);
    });

    testWidgets('a saved ladder is shown again when the player reopens', (
      tester,
    ) async {
      final database = memoryDatabase();
      addTearDown(database.close);
      await _pump(tester, ExerciseKind.ladder, database: database);
      await tester.pumpAndSettle();
      for (final label in ['Read alone', 'Call a friend', 'Order coffee']) {
        await tester.tap(find.text('$label (tr)'));
        await tester.pump();
      }
      final sliders = find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey &&
            '${(w.key! as ValueKey).value}'.startsWith('ladder-slider-'),
      );
      for (var i = 0; i < 3; i++) {
        await tester.ensureVisible(sliders.at(i));
        await tester.drag(sliders.at(i), Offset(20.0 * (i + 1), 0));
        await tester.pump();
      }
      await tapKey(tester, 'ladder-save');
      await tester.pumpAndSettle();

      await tester.pumpWidget(const SizedBox());
      await _pump(tester, ExerciseKind.ladder, database: database);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('ladder-edit')), findsOneWidget);
    });
  });

  group('thought record', () {
    testWidgets('fill the form, save, see it in history, delete it', (
      tester,
    ) async {
      final database = memoryDatabase();
      addTearDown(database.close);
      final h = await _pump(
        tester,
        ExerciseKind.thoughtRecord,
        database: database,
        textScale: 1.3,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('thought-finish')), findsNothing);
      await tapKey(tester, 'thought-start');
      await tester.pumpAndSettle();

      Future<void> next() async {
        await tapKey(tester, 'thought-next');
        await tester.pumpAndSettle();
      }

      expect(_enabled(tester, 'thought-next'), isFalse);
      await tester.enterText(
        find.byKey(const ValueKey('thought-situation')),
        'Cafe',
      );
      await tester.pump();
      await next();
      await tester.enterText(
        find.byKey(const ValueKey('thought-thought')),
        'They laugh',
      );
      await tester.pump();
      await next();
      await tapKey(tester, 'thought-feeling-anxious');
      await next();
      await tester.enterText(
        find.byKey(const ValueKey('thought-evidence-against')),
        'People wait',
      );
      await tester.pump();
      await next();
      await tester.enterText(
        find.byKey(const ValueKey('thought-balanced')),
        'It is okay',
      );
      await tester.pump();
      await next();
      await next();
      await tester.pumpAndSettle();

      final entries = await container(tester)
          .read(thoughtRecordRepositoryProvider)
          .load();
      expect(entries, hasLength(1));
      expect(entries.single.situation, 'Cafe');
      expect(entries.single.feelings, [ThoughtFeeling.anxious]);
      expectNoFrameworkError(tester);

      await tapKey(tester, 'thought-finish');
      expect(h.finishCount, 1);
    });
  });

  group('thought record history', () {
    testWidgets('earlier records are listed and can be deleted', (
      tester,
    ) async {
      final database = memoryDatabase();
      addTearDown(database.close);
      await LocalThoughtRecordRepository(database).add(
        ThoughtEntry(
          id: 'seed',
          createdAt: DateTime.utc(2026, 12, 1),
          situation: 'Seeded situation',
          thought: 'thought',
          feelings: const [ThoughtFeeling.sad],
          intensityBefore: 80,
          evidenceFor: '',
          evidenceAgainst: 'against',
          balanced: 'balanced',
          intensityAfter: 30,
        ),
      );
      await _pump(tester, ExerciseKind.thoughtRecord, database: database);
      await tester.pumpAndSettle();
      await tapKey(tester, 'thought-history');
      await tester.pumpAndSettle();
      expect(find.text('Seeded situation'), findsOneWidget);
      await tapKey(tester, 'thought-delete-seed');
      await tester.pumpAndSettle();
      await tapKey(tester, 'thought-delete-confirm');
      await tester.pumpAndSettle();
      expect(find.text('Seeded situation'), findsNothing);
      expect(
        await container(tester).read(thoughtRecordRepositoryProvider).load(),
        isEmpty,
      );
    });

    testWidgets('data erased from the store reads back as empty', (
      tester,
    ) async {
      final database = memoryDatabase();
      addTearDown(database.close);
      await LocalThoughtRecordRepository(database).add(
        ThoughtEntry(
          id: 'seed',
          createdAt: DateTime.utc(2026, 12, 1),
          situation: 's',
          thought: 't',
          feelings: const [ThoughtFeeling.sad],
          intensityBefore: 80,
          evidenceFor: '',
          evidenceAgainst: 'a',
          balanced: 'b',
          intensityAfter: 30,
        ),
      );
      await database.clear();
      await _pump(tester, ExerciseKind.thoughtRecord, database: database);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('thought-history')), findsNothing);
      expect(find.byKey(const ValueKey('thought-start')), findsOneWidget);
    });
  });
}

ProviderContainer container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
