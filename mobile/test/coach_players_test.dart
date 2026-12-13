import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/localized_text.dart';
import 'package:soz_pratik/features/coach/coach.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/practice/domain/exercise_run.dart';
import 'package:soz_pratik/features/practice/presentation/players/picture_player.dart';
import 'package:soz_pratik/features/practice/presentation/players/roleplay_player.dart';
import 'package:soz_pratik/l10n/generated/app_localizations.dart';

import 'support/coach_fakes.dart';
import 'support/journey_fixture.dart';

const _locales = [Locale('tr'), Locale('en')];

({ExerciseRun run, List<ExerciseOutcome> finished}) _run(ExerciseKind kind) {
  final fixture = fixtureExercise(kind);
  final finished = <ExerciseOutcome>[];
  return (
    run: ExerciseRun(
      exercise: fixture.exercise,
      level: fixture.level,
      onFinished: finished.add,
    ),
    finished: finished,
  );
}

Future<void> _send(
  WidgetTester tester,
  AppLocalizations l10n,
  String text,
) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump();
  await tester.tap(find.byTooltip(l10n.coachSend));
  await tester.pumpAndSettle();
}

Future<void> _see(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    150,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _see(tester, finder);
  await tester.tap(finder);
}

Future<void> _tick(WidgetTester tester, int seconds) async {
  for (var i = 0; i < seconds; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
}

PictureSpec _picture({
  String image = 'assets/images/scenes/park-picnic.webp',
  bool aiFeedback = true,
  int minSeconds = 5,
}) => PictureSpec(
  image: image,
  alt: const LocalizedText(tr: 'Parkta piknik', en: 'A picnic in a park'),
  prompts: const [
    LocalizedText(tr: 'Kim var?', en: 'Who is there?'),
    LocalizedText(tr: 'Sırada ne olur?', en: 'What happens next?'),
  ],
  minSeconds: minSeconds,
  aiFeedback: aiFeedback,
);

Future<JourneyCatalog> _realCatalog() async {
  final directory = Directory(JourneyRepository.directory);
  final index = File('${directory.path}/${JourneyRepository.indexFile}')
      .readAsStringSync();
  final decoded = jsonDecode(index) as Map<String, Object?>;
  final names = [
    decoded['sources']! as String,
    ...(decoded['galaxies']! as List).cast<String>(),
  ];
  return JourneyParser.parse(
    index: index,
    files: {
      for (final name in names)
        name: File('${directory.path}/$name').readAsStringSync(),
    },
  );
}

void main() {
  for (final locale in _locales) {
    final l10n = lookupAppLocalizations(locale);

    group('RoleplayPlayer (${locale.languageCode})', () {
      Future<(ExerciseRun, List<ExerciseOutcome>)> pump(
        WidgetTester tester, {
        FakeCoachRepository? repository,
        MemoryConsentRepository? consent,
        double textScale = 1,
      }) async {
        final harness = _run(ExerciseKind.roleplay);
        await pumpCoach(
          tester,
          RoleplayPlayer(
            run: harness.run,
            spec: harness.run.exercise.spec as RoleplaySpec,
          ),
          locale: locale,
          textScale: textScale,
          overrides: coachOverrides(
            repository: repository,
            consent: consent ?? MemoryConsentRepository(grantedConsent()),
          ),
        );
        return (harness.run, harness.finished);
      }

      testWidgets('plays to the end and finishes exactly once', (tester) async {
        final repository = FakeCoachRepository();
        final (run, finished) = await pump(tester, repository: repository);
        final spec = run.exercise.spec as RoleplaySpec;

        expect(find.text(spec.opening.resolve(locale)), findsOneWidget);
        expect(find.text(l10n.coachRoleplayTurnProgress(0, 3)), findsOneWidget);
        expect(find.text(l10n.coachSpeakAloudTip), findsOneWidget);

        await _send(tester, l10n, 'One');
        expect(find.text(l10n.coachRoleplayTurnProgress(1, 3)), findsOneWidget);
        await _send(tester, l10n, 'Two');
        expect(finished, isEmpty);
        expect(find.text(l10n.coachRoleplayWrapTitle), findsNothing);
        await _send(tester, l10n, 'Three');

        expect(find.text(l10n.coachRoleplayWrapTitle), findsOneWidget);
        expect(find.text(l10n.coachRoleplayWrapSummary(3)), findsOneWidget);
        expect(find.byType(TextField), findsNothing);
        expect(finished, isEmpty);
        expect(repository.requests.last.focus, spec.focus.resolve(locale));
        expect(repository.requests.last.goal, spec.goal.resolve(locale));

        final button = find.text(l10n.coachRoleplayFinish);
        await _tap(tester, button);
        await tester.pumpAndSettle();
        await tester.tap(button, warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(finished, hasLength(1));
      });

      testWidgets('asks for consent before the first message', (tester) async {
        final repository = FakeCoachRepository();
        await pump(
          tester,
          repository: repository,
          consent: MemoryConsentRepository(),
        );
        await tester.enterText(find.byType(TextField), 'Hello');
        await tester.pump();
        await tester.tap(find.byTooltip(l10n.coachSend));
        await tester.pumpAndSettle();
        expect(find.text(l10n.coachConsentTitle), findsOneWidget);
        expect(repository.requests, isEmpty);
        await tester.tap(find.text(l10n.coachConsentDecline));
        await tester.pumpAndSettle();
        expect(repository.requests, isEmpty);
        expect(find.text(l10n.coachRoleplayTurnProgress(0, 3)), findsOneWidget);
        expect(find.text(l10n.coachErrorConsentRequired), findsOneWidget);
        expect(find.text(l10n.coachConsentAllow), findsOneWidget);
      });

      testWidgets('shows the crisis card and does not advance', (tester) async {
        final repository = FakeCoachRepository();
        await pump(tester, repository: repository);
        await _send(
          tester,
          l10n,
          locale.languageCode == 'tr'
              ? 'Kendimi öldürmek istiyorum'
              : 'I want to kill myself',
        );
        expect(find.text(l10n.coachCrisisCardTitle), findsOneWidget);
        expect(repository.requests, isEmpty);
        expect(find.text(l10n.coachRoleplayTurnProgress(0, 3)), findsOneWidget);
      });

      testWidgets('fits 360 px at 1.3x text', (tester) async {
        await pump(tester, textScale: 1.3);
        await _send(tester, l10n, 'Hello there, nice to meet you.');
        expect(tester.takeException(), isNull);
      });
    });

    group('PicturePlayer (${locale.languageCode})', () {
      Future<List<ExerciseOutcome>> pump(
        WidgetTester tester,
        PictureSpec spec, {
        FakeCoachRepository? repository,
        MemoryConsentRepository? consent,
        double textScale = 1,
      }) async {
        final harness = _run(ExerciseKind.picture);
        await pumpCoach(
          tester,
          PicturePlayer(run: harness.run, spec: spec),
          locale: locale,
          textScale: textScale,
          overrides: coachOverrides(
            repository: repository,
            consent: consent ?? MemoryConsentRepository(grantedConsent()),
          ),
        );
        return harness.finished;
      }

      testWidgets('timer reaches the goal and then finishes once', (
        tester,
      ) async {
        final finished = await pump(tester, _picture());
        expect(find.text('00:00'), findsOneWidget);
        expect(find.text(l10n.coachPictureTarget(5)), findsOneWidget);

        await _tap(tester, find.text(l10n.coachPictureStart));
        await _tick(tester, 3);
        expect(find.text('00:03'), findsOneWidget);
        await _tap(tester, find.text(l10n.coachPicturePause));
        await _tick(tester, 2);
        expect(find.text('00:03'), findsOneWidget);
        await _tap(tester, find.text(l10n.coachPictureResume));
        await _tick(tester, 2);
        expect(find.text('00:05'), findsOneWidget);
        await _see(tester, find.text(l10n.coachPictureReached));
        expect(find.text(l10n.coachPictureReached), findsOneWidget);

        final finish = find.text(l10n.coachPictureFinish);
        await _tap(tester, finish);
        await tester.pumpAndSettle();
        expect(find.text(l10n.coachPictureEarlyTitle), findsNothing);
        expect(finished, hasLength(1));
      });

      testWidgets('reset returns to zero', (tester) async {
        await pump(tester, _picture());
        await _tap(tester, find.text(l10n.coachPictureStart));
        await _tick(tester, 2);
        await _tap(tester, find.text(l10n.coachPictureReset));
        await tester.pump();
        expect(find.text('00:00'), findsOneWidget);
        expect(find.text(l10n.coachPictureStart), findsOneWidget);
      });

      testWidgets('finishing early needs a confirmation', (tester) async {
        final finished = await pump(tester, _picture());
        final finish = find.text(l10n.coachPictureFinish);
        await _tap(tester, finish);
        await tester.pumpAndSettle();
        expect(find.text(l10n.coachPictureEarlyTitle), findsOneWidget);
        await _tap(tester, find.text(l10n.coachPictureEarlyContinue));
        await tester.pumpAndSettle();
        expect(finished, isEmpty);

        await _tap(tester, finish);
        await tester.pumpAndSettle();
        await _tap(tester, find.text(l10n.coachPictureEarlyFinish));
        await tester.pumpAndSettle();
        expect(finished, hasLength(1));
      });

      testWidgets('prompts can be browsed', (tester) async {
        await pump(tester, _picture());
        expect(find.text(l10n.coachPicturePromptCounter(1, 2)), findsOneWidget);
        await _tap(tester, find.byTooltip(l10n.coachPictureNext));
        await tester.pump();
        expect(find.text(l10n.coachPicturePromptCounter(2, 2)), findsOneWidget);
        await _tap(tester, find.byTooltip(l10n.coachPictureNext));
        await tester.pump();
        expect(find.text(l10n.coachPicturePromptCounter(1, 2)), findsOneWidget);
      });

      testWidgets('a missing image falls back with the alt text kept', (
        tester,
      ) async {
        await pump(
          tester,
          _picture(image: 'assets/images/scenes/missing.webp'),
        );
        await tester.pump();
        expect(find.text(l10n.coachPictureImageFallback), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('the coach adds questions after consent', (tester) async {
        final repository = FakeCoachRepository();
        final consent = MemoryConsentRepository();
        await pump(
          tester,
          _picture(),
          repository: repository,
          consent: consent,
        );
        await _tap(tester, find.text(l10n.coachPictureAsk));
        await tester.pumpAndSettle();
        expect(find.text(l10n.coachConsentTitle), findsOneWidget);
        expect(repository.requests, isEmpty);
        await _tap(tester, find.text(l10n.coachConsentAllow));
        await tester.pumpAndSettle();

        expect(consent.value?.granted, isTrue);
        final request = repository.requests.single;
        expect(request.mode, CoachMode.sceneQuestions);
        expect(
          request.sceneAlt,
          locale.languageCode == 'tr' ? 'Parkta piknik' : 'A picnic in a park',
        );
        expect(request.scenePrompts, hasLength(2));
        await _see(tester, find.text(l10n.coachPictureAsked));
        expect(find.text(l10n.coachPictureAsked), findsOneWidget);
        final counter = find.text(l10n.coachPicturePromptCounter(3, 4));
        await tester.scrollUntilVisible(
          counter,
          -150,
          scrollable: find.byType(Scrollable).first,
        );
        expect(counter, findsOneWidget);
        expect(find.text(l10n.coachPictureAiBadge), findsOneWidget);
        expect(find.text('What is the weather like?'), findsOneWidget);
      });

      testWidgets('without consent no questions are invented', (tester) async {
        final repository = FakeCoachRepository();
        await pump(
          tester,
          _picture(),
          repository: repository,
          consent: MemoryConsentRepository(grantedConsent(granted: false)),
        );
        await _tap(tester, find.text(l10n.coachPictureAsk));
        await tester.pumpAndSettle();
        expect(repository.requests, isEmpty);
        expect(find.text(l10n.coachErrorConsentRequired), findsOneWidget);
        expect(find.text(l10n.coachPicturePromptCounter(3, 5)), findsNothing);
      });

      testWidgets('asking is capped and failures are explained', (
        tester,
      ) async {
        var calls = 0;
        final repository = FakeCoachRepository((request) {
          calls++;
          if (calls == 1) throw const CoachNetworkException();
          return CoachReply(
            text: 'More',
            source: CoachSource.grok,
            questions: ['Q$calls a?', 'Q$calls b?'],
          );
        });
        await pump(tester, _picture(), repository: repository);
        final ask = find.text(l10n.coachPictureAsk);
        await _tap(tester, ask);
        await tester.pumpAndSettle();
        expect(find.text(l10n.coachErrorNetwork), findsOneWidget);

        for (var i = 0; i < 3; i++) {
          await _tap(tester, ask);
          await tester.pumpAndSettle();
        }
        expect(find.text(l10n.coachPictureAskLimit), findsOneWidget);
        expect(
          tester
              .widget<OutlinedButton>(
                find.ancestor(of: ask, matching: find.byType(OutlinedButton)),
              )
              .onPressed,
          isNull,
        );
        expect(repository.requests, hasLength(4));
      });

      testWidgets('no ask button when the exercise has no AI feedback', (
        tester,
      ) async {
        await pump(tester, _picture(aiFeedback: false));
        expect(find.text(l10n.coachPictureAsk), findsNothing);
      });

      testWidgets('fits 360 px at 1.3x text', (tester) async {
        await pump(tester, _picture(), textScale: 1.3);
        await _tap(tester, find.text(l10n.coachPictureAsk));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    });
  }

  group('real journey content', () {
    late JourneyCatalog catalog;
    setUpAll(() async => catalog = await _realCatalog());

    test('every roleplay uses a scenario the coach knows', () {
      final scenarios = {
        for (final e in catalog.exercises)
          if (e.spec case final RoleplaySpec spec) spec.scenario,
      };
      expect(scenarios, isNotEmpty);
      expect(RoleplayScenario.values, containsAll(scenarios));
    });

    for (final locale in _locales) {
      testWidgets(
        'every roleplay and picture renders (${locale.languageCode})',
        (tester) async {
          final l10n = lookupAppLocalizations(locale);
          var checked = 0;
          for (final exercise in catalog.exercises) {
            final spec = exercise.spec;
            if (spec is! RoleplaySpec && spec is! PictureSpec) continue;
            final level = catalog.levels.firstWhere(
              (l) => l.exercises.contains(exercise),
            );
            final run = ExerciseRun(
              exercise: exercise,
              level: level,
              onFinished: (_) {},
            );
            await pumpCoach(
              tester,
              switch (spec) {
                final RoleplaySpec spec => RoleplayPlayer(run: run, spec: spec),
                final PictureSpec spec => PicturePlayer(run: run, spec: spec),
                _ => const SizedBox.shrink(),
              },
              locale: locale,
              textScale: 1.3,
              overrides: coachOverrides(
                consent: MemoryConsentRepository(grantedConsent()),
              ),
            );
            if (spec is RoleplaySpec) {
              await tester.enterText(find.byType(TextField), 'Hello');
              await tester.pump();
              await tester.tap(find.byTooltip(l10n.coachSend));
              await tester.pumpAndSettle();
              expect(find.text('Reply 1'), findsOneWidget, reason: exercise.id);
            } else if (spec is PictureSpec && spec.aiFeedback) {
              await _tap(tester, find.text(l10n.coachPictureAsk));
              await tester.pumpAndSettle();
              await _see(tester, find.text(l10n.coachPictureAsked));
              expect(find.text(l10n.coachPictureAsked), findsOneWidget);
            }
            expect(tester.takeException(), isNull, reason: exercise.id);
            checked++;
          }
          expect(checked, greaterThanOrEqualTo(14));
        },
      );
    }
  });
}
