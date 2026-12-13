import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/core/data/local_database.dart';

import '../data/intake_documents.dart';
import '../data/intake_repository.dart';
import '../domain/intake_answers.dart';
import '../domain/intake_narrative.dart';
import '../domain/intake_profile.dart';
import '../domain/intake_scores.dart';

final intakeRepositoryProvider = Provider<IntakeRepository>(
  (ref) => LocalIntakeRepository(ref.watch(localDatabaseProvider)),
);

final intakeClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

final intakeSnapshotProvider =
    AsyncNotifierProvider<IntakeController, IntakeSnapshot>(
      IntakeController.new,
    );

final class IntakeController extends AsyncNotifier<IntakeSnapshot> {
  @override
  Future<IntakeSnapshot> build() => ref.watch(intakeRepositoryProvider).load();

  DateTime get _now => ref.read(intakeClockProvider)().toUtc();

  Future<void> startNew(String locale) async {
    final snapshot = await ref
        .read(intakeRepositoryProvider)
        .saveDraft(IntakeDraft.start(locale: locale, now: _now));
    if (ref.mounted) state = AsyncData(snapshot);
  }

  /// Continues the saved draft, or opens a new one when none exists.
  Future<void> resumeOrStart(String locale) async {
    final current = state.value ?? await future;
    if (current.draft != null) return;
    await startNew(locale);
  }

  Future<void> edit(IntakeAnswers answers) async {
    final draft = _draft;
    if (draft == null) return;
    await _store(draft.edited(answers, _now));
  }

  Future<void> next() => _move(1);

  Future<void> back() => _move(-1);

  Future<void> skip() async {
    final draft = _draft;
    if (draft == null) return;
    await _store(draft.skipping(_now));
  }

  Future<void> discard() async {
    final snapshot = await ref.read(intakeRepositoryProvider).discardDraft();
    if (ref.mounted) state = AsyncData(snapshot);
  }

  /// Writes the history row and the coach profile, then drops the draft.
  /// Returns null when there is no draft or the summary is too short to store.
  Future<IntakeResult?> complete({
    required String summary,
    IntakeNarrative? narrative,
  }) async {
    final draft = _draft;
    if (draft == null) return null;
    if (cleanIntakeSummary(summary).length < 20) return null;
    final now = _now;
    final scores = IntakeScores.compute(draft.answers);
    var profile = IntakeCoachProfile.fromScores(
      scores: scores,
      updatedAt: now,
      locale: draft.locale,
      summary: summary,
    );
    if (narrative != null && acceptsModelSummary(narrative.summary)) {
      profile = profile.copyWith(summary: narrative.summary, updatedAt: now);
    }
    final result = IntakeResult(
      id: draft.id,
      completedAt: now,
      locale: draft.locale,
      answers: draft.answers,
      scores: scores,
      narrative: narrative,
      profile: profile,
    );
    final snapshot = await ref.read(intakeRepositoryProvider).commit(result);
    if (ref.mounted) state = AsyncData(snapshot);
    return result;
  }

  Future<void> attachNarrative(
    String resultId,
    IntakeNarrative narrative,
  ) async {
    final snapshot = await ref
        .read(intakeRepositoryProvider)
        .attachNarrative(
          resultId: resultId,
          narrative: narrative,
          updatedAt: _now,
        );
    if (ref.mounted) state = AsyncData(snapshot);
  }

  IntakeDraft? get _draft => state.value?.draft;

  Future<void> _move(int delta) async {
    final draft = _draft;
    if (draft == null) return;
    await _store(draft.moved(delta, _now));
  }

  Future<void> _store(IntakeDraft draft) async {
    final snapshot = await ref.read(intakeRepositoryProvider).saveDraft(draft);
    if (ref.mounted) state = AsyncData(snapshot);
  }
}
