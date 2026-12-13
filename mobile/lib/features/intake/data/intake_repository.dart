import 'dart:convert';

import 'package:soz_pratik/core/data/local_database.dart';

import '../domain/intake_narrative.dart';
import '../domain/intake_profile.dart';
import 'intake_documents.dart';

abstract interface class IntakeRepository {
  Future<IntakeSnapshot> load();
  Future<IntakeSnapshot> saveDraft(IntakeDraft draft);
  Future<IntakeSnapshot> discardDraft();
  Future<IntakeSnapshot> commit(IntakeResult result);

  /// Stores a model narrative beside the local scores. The coach-profile
  /// summary changes only when [narrative.summary] passes the safety check,
  /// and only when this result is the latest one.
  Future<IntakeSnapshot> attachNarrative({
    required String resultId,
    required IntakeNarrative narrative,
    required DateTime updatedAt,
  });
}

List<IntakeResult> retainNewestResults(List<IntakeResult> items) {
  if (items.length <= intakeMaxStoredResults) return items;
  return items.sublist(items.length - intakeMaxStoredResults);
}

IntakeSnapshot committedSnapshot({
  required IntakeSnapshot snapshot,
  required IntakeResult result,
}) {
  final kept = snapshot.results.where((item) => item.id != result.id);
  return IntakeSnapshot(
    results: retainNewestResults([...kept, result]),
    profile: result.profile,
  );
}

IntakeSnapshot withNarrative({
  required IntakeSnapshot snapshot,
  required String resultId,
  required IntakeNarrative narrative,
  required DateTime updatedAt,
}) {
  final index = snapshot.results.indexWhere((item) => item.id == resultId);
  if (index < 0) return snapshot;
  final current = snapshot.results[index];
  final profile = acceptsModelSummary(narrative.summary)
      ? current.profile.copyWith(
          summary: narrative.summary,
          updatedAt: updatedAt,
        )
      : current.profile;
  final results = [...snapshot.results];
  results[index] = current.copyWith(narrative: narrative, profile: profile);
  final latest = index == results.length - 1;
  return IntakeSnapshot(
    draft: snapshot.draft,
    results: results,
    profile: latest ? profile : snapshot.profile,
  );
}

final class LocalIntakeRepository implements IntakeRepository {
  const LocalIntakeRepository(this.database);

  final LocalDatabase database;

  @override
  Future<IntakeSnapshot> load() async {
    final draft = await _read(intakeDraftKey, IntakeDraft.tryParse);
    final results = await _read(intakeResultsKey, _results) ?? const [];
    final profile = await _read(
      intakeCoachProfileKey,
      IntakeCoachProfile.tryParse,
    );
    return IntakeSnapshot(draft: draft, results: results, profile: profile);
  }

  @override
  Future<IntakeSnapshot> saveDraft(IntakeDraft draft) =>
      database.transaction(() async {
        final snapshot = (await load()).copyWith(draft: draft);
        await _write(intakeDraftKey, draft.toJson());
        return snapshot;
      });

  @override
  Future<IntakeSnapshot> discardDraft() => database.transaction(() async {
    final snapshot = (await load()).copyWith(clearDraft: true);
    await database.delete(intakeDraftKey);
    return snapshot;
  });

  @override
  Future<IntakeSnapshot> commit(IntakeResult result) =>
      database.transaction(() async {
        final snapshot = committedSnapshot(
          snapshot: await load(),
          result: result,
        );
        await _write(intakeResultsKey, {
          'version': 1,
          'items': [for (final item in snapshot.results) item.toJson()],
        });
        await _write(intakeCoachProfileKey, result.profile.toJson());
        await database.delete(intakeDraftKey);
        return snapshot;
      });

  @override
  Future<IntakeSnapshot> attachNarrative({
    required String resultId,
    required IntakeNarrative narrative,
    required DateTime updatedAt,
  }) => database.transaction(() async {
    final current = await load();
    final snapshot = withNarrative(
      snapshot: current,
      resultId: resultId,
      narrative: narrative,
      updatedAt: updatedAt,
    );
    if (identical(snapshot, current)) return current;
    await _write(intakeResultsKey, {
      'version': 1,
      'items': [for (final item in snapshot.results) item.toJson()],
    });
    final latest =
        snapshot.results.isNotEmpty && snapshot.results.last.id == resultId;
    if (latest && snapshot.profile != null) {
      await _write(intakeCoachProfileKey, snapshot.profile!.toJson());
    }
    return snapshot;
  });

  Future<T?> _read<T>(String key, T? Function(Object? json) parse) async {
    final stored = await database.read(key);
    if (stored == null) return null;
    try {
      return parse(jsonDecode(stored));
    } on FormatException {
      return null;
    }
  }

  Future<void> _write(String key, Map<String, Object?> json) =>
      database.write(key, jsonEncode(json));
}

List<IntakeResult>? _results(Object? json) {
  if (json is! Map || json['version'] != 1) return const [];
  final items = json['items'];
  if (items is! List) return const [];
  return [
    for (final item in items)
      if (IntakeResult.tryParse(item) case final result?) result,
  ];
}
