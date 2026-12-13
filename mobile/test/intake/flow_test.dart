import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/features/intake/application/intake_ai.dart';
import 'package:soz_pratik/features/intake/application/intake_controller.dart';
import 'package:soz_pratik/features/intake/domain/intake_answers.dart';
import 'package:soz_pratik/features/intake/domain/intake_ids.dart';
import 'package:soz_pratik/features/intake/domain/intake_narrative.dart';
import 'package:soz_pratik/features/intake/domain/intake_routes.dart';
import 'package:soz_pratik/features/intake/domain/intake_scores.dart';
import 'package:soz_pratik/features/intake/presentation/intake_labels.dart';
import 'package:soz_pratik/features/intake/presentation/intake_screen.dart';
import 'package:soz_pratik/features/journey/domain/exercise_spec.dart';
import 'package:soz_pratik/features/journey/presentation/map/planet_node.dart';
import 'package:soz_pratik/features/profile/profile.dart';

import '../support/account_harness.dart';
import '../support/journey_harness.dart' hide enLocale, trLocale;
import 'memory_intake_repository.dart';

final class _QuietAi implements IntakeAiClient {
  int calls = 0;

  @override
  Future<IntakeNarrative> analyze({
    required String locale,
    required Map<String, Object?> payload,
  }) async {
    calls++;
    return const IntakeNarrative(
      summary: 'Phone calls are the place you most want to feel steadier.',
      strengths: ['You already notice tension early.'],
      priorities: ['Start with easy onsets on short words.'],
      startLevel: 6,
      techniques: [IntakeTechnique.easyOnset],
      situations: [IntakeSituation.phone],
      weeklyTarget: 50,
      flags: [],
      disclaimer: 'This is practice guidance, not a diagnosis.',
    );
  }

  @override
  Future<List<String>> followups({
    required String locale,
    required Map<String, Object?> payload,
  }) async {
    calls++;
    return const ['Birinci soru?', 'İkinci soru?', 'Üçüncü soru?'];
  }
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) => tester
    .scrollUntilVisible(finder, 400, scrollable: find.byType(Scrollable).last);

Future<void> _tap(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('reading passages stay near 120 words', () {
    for (final locale in [const Locale('tr'), const Locale('en')]) {
      final words = lookupAppLocalizations(locale).intakeReadingPassage
          .split(RegExp(r'\s+'))
          .where((word) => word.isNotEmpty)
          .length;
      expect(words, inInclusiveRange(100, 150), reason: locale.languageCode);
    }
  });

  test('model payload keeps the note and drops transcripts', () {
    const answers = IntakeAnswers(
      feelingsNote: 'a private note',
      readingTranscript: 'do not send this recording',
      followupQuestions: ['Nasıl?'],
      followupAnswers: ['Kısaca.'],
    );
    final payload = intakeModelPayload(
      scores: IntakeScores.compute(answers).toJson(),
      note: answers.feelingsNote,
      questions: answers.followupQuestions,
      answers: answers.followupAnswers,
    );
    final encoded = payload.toString();
    expect(encoded, contains('a private note'));
    expect(encoded, isNot(contains('do not send')));
    expect(intakeScenarioFor(IntakeSituation.phone), RoleplayScenario.phone);
    expect(intakeScenarioFor(IntakeSituation.reading), isNull);
    expect(intakeLevelForSituation(IntakeSituation.reading), 14);
  });

  for (final locale in [trLocale, enLocale]) {
    testWidgets(
      'every module fits at 360 px and 1.3x text (${locale.languageCode})',
      (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        final memory = MemoryIntakeRepository();
        final l10n = lookupAppLocalizations(locale);
        await pumpAccountScreen(
          tester,
          const IntakeScreen(),
          locale: locale,
          size: const Size(360, 800),
          textScale: 1.3,
          profile: MemoryProfileRepository(ageGroup: AgeGroup.minor),
          overrides: [intakeRepositoryProvider.overrideWithValue(memory)],
        );
        await _tap(tester, 'intake-start');
        for (final module in IntakeModule.values) {
          expect(find.text(intakeModuleTitle(l10n, module)), findsOneWidget);
          if (module == IntakeModule.followup) {
            await _tap(tester, 'intake-finish');
          } else {
            await _tap(tester, 'intake-skip');
          }
        }
        final disclaimer = find.byKey(const ValueKey('intake-disclaimer'));
        await _scrollTo(tester, disclaimer);
        expect(disclaimer, findsOneWidget);
        expect(tester.takeException(), isNull);
        expect(memory.snapshot.latest?.profile.summary.length, greaterThan(20));
      },
    );
  }

  testWidgets('a private note stays out of the coach summary', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final memory = MemoryIntakeRepository();
    final container = await pumpAccountScreen(
      tester,
      const IntakeScreen(),
      profile: MemoryProfileRepository(ageGroup: AgeGroup.minor),
      overrides: [intakeRepositoryProvider.overrideWithValue(memory)],
    );
    await _tap(tester, 'intake-start');
    for (var step = 0; step < 4; step++) {
      await _tap(tester, 'intake-skip');
    }
    final note = find.byType(TextField);
    await _scrollTo(tester, note);
    await tester.enterText(note, 'GIZLI NOT 42');
    await tester.pumpAndSettle();
    await _tap(tester, 'intake-next');
    await _tap(tester, 'intake-skip');
    await _tap(tester, 'intake-skip');
    await _tap(tester, 'intake-finish');
    final summary = container
        .read(intakeSnapshotProvider)
        .requireValue
        .profile!
        .summary;
    expect(summary, isNot(contains('GIZLI')));
    expect(summary.length, greaterThan(20));
  });

  testWidgets(
    'adult onset shows a calm referral, crisis text does not call the model',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final ai = _QuietAi();
      final memory = MemoryIntakeRepository();
      await pumpAccountScreen(
        tester,
        const IntakeScreen(),
        profile: MemoryProfileRepository(ageGroup: AgeGroup.minor),
        overrides: [
          intakeRepositoryProvider.overrideWithValue(memory),
          intakeAiClientProvider.overrideWithValue(ai),
        ],
      );
      await _tap(tester, 'intake-start');
      await _tap(tester, 'intake-onset-adulthood');
      final referral = find.byKey(const ValueKey('intake-referral'));
      await _scrollTo(tester, referral);
      expect(referral, findsOneWidget);
      for (var step = 0; step < 4; step++) {
        await _tap(tester, 'intake-skip');
      }
      final note = find.byType(TextField);
      await _scrollTo(tester, note);
      await tester.enterText(note, 'öldürücü bir sunum');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('intake-crisis')), findsNothing);
      await tester.enterText(
        find.byType(TextField),
        'kendime zarar vermek istiyorum',
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('intake-crisis')), findsOneWidget);
      await _tap(tester, 'intake-next');
      await _tap(tester, 'intake-skip');
      await _tap(tester, 'intake-skip');
      await _tap(tester, 'intake-finish');
      expect(ai.calls, 0);
      expect(find.byKey(const ValueKey('intake-results')), findsOneWidget);
    },
  );

  testWidgets('later snoozes the reminder and now opens the check', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final memory = MemoryIntakeRepository();
    await pumpJourney(
      tester,
      locale: trLocale,
      showIntakeReminder: true,
      overrides: [intakeRepositoryProvider.overrideWithValue(memory)],
    );
    final planet = find.byWidgetPredicate((widget) => widget is PlanetNode);
    await tester.ensureVisible(planet.first);
    await tester.tap(planet.first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('level-sheet-cta')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('intake-reminder-now')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('intake-reminder-later')));
    await tester.pumpAndSettle();
    expect(find.textContaining('runner:'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(planet.first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('level-sheet-cta')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('intake-reminder-now')), findsNothing);
    expect(find.textContaining('runner:'), findsOneWidget);
  });

  testWidgets('do it now opens the intake instead of the exercise', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpJourney(
      tester,
      showIntakeReminder: true,
      overrides: [
        intakeRepositoryProvider.overrideWithValue(MemoryIntakeRepository()),
      ],
    );
    final planet = find.byWidgetPredicate((widget) => widget is PlanetNode);
    await tester.ensureVisible(planet.first);
    await tester.tap(planet.first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('level-sheet-cta')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('intake-reminder-now')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('intake-flow')), findsOneWidget);
    expect(find.textContaining('runner:'), findsNothing);
  });
}
