import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/features/coach/domain/learner_profile.dart';
import 'package:soz_pratik/features/intake/application/intake_controller.dart';
import 'package:soz_pratik/features/intake/data/intake_documents.dart';
import 'package:soz_pratik/features/intake/data/intake_repository.dart';
import 'package:soz_pratik/features/intake/domain/intake_answers.dart';
import 'package:soz_pratik/features/intake/domain/intake_ids.dart';
import 'package:soz_pratik/features/intake/domain/intake_narrative.dart';
import 'package:soz_pratik/features/intake/domain/intake_profile.dart';
import 'package:soz_pratik/features/intake/domain/intake_scores.dart';
import 'package:soz_pratik/features/intake/domain/intake_trend.dart';

import 'memory_intake_repository.dart';

const _summary = 'A typical week is moderate, and phone calls are harder.';

IntakeNarrative _narrative(String summary) => IntakeNarrative(
  summary: summary,
  strengths: const ['You already notice tension early.'],
  priorities: const ['Start with easy onsets on short words.'],
  startLevel: 6,
  techniques: const [IntakeTechnique.easyOnset],
  situations: const [IntakeSituation.phone],
  weeklyTarget: 50,
  flags: const [],
  disclaimer: 'This is practice guidance, not a diagnosis.',
);

IntakeResult _result(String id, {int? severity = 3}) {
  final answers = IntakeAnswers(severityTypical: severity);
  final scores = IntakeScores.compute(answers);
  return IntakeResult(
    id: id,
    completedAt: DateTime.utc(2026, 12, 14),
    locale: 'tr',
    answers: answers,
    scores: scores,
    narrative: null,
    profile: IntakeCoachProfile.fromScores(
      scores: scores,
      updatedAt: DateTime.utc(2026, 12, 14),
      locale: 'tr',
      summary: _summary,
    ),
  );
}

void main() {
  test(
    'a draft resumes, a skip clears only that module, and clear wipes it',
    () async {
      final database = LocalDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = LocalIntakeRepository(database);
      final started = DateTime.utc(2026, 12, 14, 9);
      final draft = IntakeDraft.start(locale: 'TR', now: started, id: 'draft-1')
          .edited(
            const IntakeAnswers(onset: OnsetAge.childhood, severityTypical: 4),
            started,
          );

      await repository.saveDraft(draft);
      final loaded = await repository.load();
      expect(loaded.draft?.id, 'draft-1');
      expect(loaded.draft?.locale, 'tr');
      expect(loaded.draft?.answers.onset, OnsetAge.childhood);
      expect(loaded.draft?.answers.severityTypical, 4);

      final skipped = loaded.draft!.skipping(
        started.add(const Duration(minutes: 1)),
      );
      await repository.saveDraft(skipped);
      final afterSkip = (await repository.load()).draft!;
      expect(afterSkip.module, IntakeModule.speech);
      expect(afterSkip.answers.onset, isNull);
      expect(afterSkip.answers.severityTypical, 4);
      expect(afterSkip.skipped, {IntakeModule.background});

      final resumed = afterSkip
          .moved(-1, started)
          .edited(const IntakeAnswers(onset: OnsetAge.adolescence), started);
      expect(resumed.module, IntakeModule.background);
      expect(resumed.skipped, isEmpty);

      await repository.commit(_result('draft-1', severity: 4));
      final finished = await repository.load();
      expect(finished.draft, isNull);
      expect(finished.results, hasLength(1));
      expect(finished.results.single.scores.severity, 4);
      expect(finished.profile?.severity, 4);
      expect(finished.profile?.locale, 'tr');

      final storedRaw = (await database.read(intakeCoachProfileKey))!;
      expect(LearnerProfile.tryParse(storedRaw), isNotNull);
      final stored = jsonDecode(storedRaw);
      expect((stored as Map).keys.toList(), [
        'version',
        'updatedAt',
        'locale',
        'severity',
        'situations',
        'avoidance',
        'anxiety',
        'goals',
        'techniques',
        'flags',
        'summary',
      ]);

      await database.clear();
      final wiped = await repository.load();
      expect(wiped.draft, isNull);
      expect(wiped.results, isEmpty);
      expect(wiped.profile, isNull);
    },
  );

  test(
    'a broken document is ignored and history keeps the newest 24',
    () async {
      final database = LocalDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = LocalIntakeRepository(database);
      await database.write(intakeDraftKey, '{');
      await database.write(intakeResultsKey, '{"version": 9}');
      expect((await repository.load()).draft, isNull);
      expect((await repository.load()).results, isEmpty);

      for (var index = 0; index < 25; index++) {
        await repository.commit(_result('r$index', severity: index % 9));
      }
      final history = await repository.load();
      expect(history.results, hasLength(24));
      expect(history.results.first.id, 'r1');
      expect(history.results.last.id, 'r24');
      expect(history.profile?.severity, 24 % 9);
    },
  );

  test(
    'an unsafe model summary does not replace the local coach summary',
    () async {
      final database = LocalDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = LocalIntakeRepository(database);
      await repository.commit(_result('one'));
      final safe = _narrative(
        'Phone calls are the place you most want to feel steadier.',
      );
      final unsafe = _narrative(
        'Write me at someone@example.com about this week.',
      );

      await repository.attachNarrative(
        resultId: 'one',
        narrative: unsafe,
        updatedAt: DateTime.utc(2026, 12, 14, 12),
      );
      final kept = await repository.load();
      expect(kept.results.single.narrative?.summary, contains('@'));
      expect(kept.profile?.summary, _summary);
      expect(kept.results.single.profile.summary, _summary);

      await repository.attachNarrative(
        resultId: 'one',
        narrative: safe,
        updatedAt: DateTime.utc(2026, 12, 14, 13),
      );
      final replaced = await repository.load();
      expect(replaced.profile?.summary, safe.summary);
      expect(replaced.results.single.scores.severity, 3);
    },
  );

  test('the controller resumes a draft and refuses a short summary', () async {
    final memory = MemoryIntakeRepository();
    final container = ProviderContainer(
      overrides: [
        intakeRepositoryProvider.overrideWithValue(memory),
        intakeClockProvider.overrideWithValue(
          () => DateTime.utc(2026, 12, 14, 10),
        ),
      ],
    );
    addTearDown(container.dispose);
    final notifier = container.read(intakeSnapshotProvider.notifier);
    await container.read(intakeSnapshotProvider.future);

    await notifier.startNew('en');
    var draft = container.read(intakeSnapshotProvider).requireValue.draft!;
    await notifier.edit(
      draft.answers.copyWith(onset: OnsetAge.adulthood, severityTypical: 6),
    );
    await notifier.skip();
    draft = container.read(intakeSnapshotProvider).requireValue.draft!;
    expect(draft.module, IntakeModule.speech);
    expect(draft.answers.onset, isNull);
    expect(draft.skipped, {IntakeModule.background});

    expect(await notifier.complete(summary: 'too short'), isNull);
    expect(
      container.read(intakeSnapshotProvider).requireValue.draft,
      isNotNull,
    );

    final finished = await notifier.complete(summary: _summary);
    expect(finished?.profile.severity, 6);
    expect(finished?.answers.onset, isNull);
    final snapshot = container.read(intakeSnapshotProvider).requireValue;
    expect(snapshot.draft, isNull);
    expect(snapshot.completed, isTrue);

    final restarted = ProviderContainer(
      overrides: [intakeRepositoryProvider.overrideWithValue(memory)],
    );
    addTearDown(restarted.dispose);
    final again = await restarted.read(intakeSnapshotProvider.future);
    expect(again.draft, isNull);
    expect(again.latest?.id, finished?.id);
    expect(again.profile?.summary, _summary);
  });

  test('reminder stays hidden after completion or a session snooze', () {
    expect(
      intakeReminderGate(completed: false, snoozed: false),
      IntakeReminderGate.show,
    );
    expect(
      intakeReminderGate(completed: true, snoozed: false),
      IntakeReminderGate.completed,
    );
    expect(
      intakeReminderGate(completed: false, snoozed: true),
      IntakeReminderGate.snoozed,
    );
    expect(
      intakeReminderGate(completed: true, snoozed: true),
      IntakeReminderGate.completed,
    );
  });

  test('severity trend compares the latest rating with the previous one', () {
    expect(intakeSeverityTrend(const []), IntakeTrend.empty);
    expect(intakeSeverityTrend(const [null]), IntakeTrend.unrated);
    expect(intakeSeverityTrend(const [4]), IntakeTrend.first);
    expect(intakeSeverityTrend(const [null, 4]), IntakeTrend.first);
    expect(intakeSeverityTrend(const [5, 3]), IntakeTrend.easier);
    expect(intakeSeverityTrend(const [3, 3]), IntakeTrend.same);
    expect(intakeSeverityTrend(const [2, null, 4]), IntakeTrend.harder);
  });
}
