import '../domain/intake_answers.dart';
import '../domain/intake_narrative.dart';
import '../domain/intake_profile.dart';
import '../domain/intake_scores.dart';

const intakeDraftKey = 'intake.draft.v1';
const intakeResultsKey = 'intake.results.v1';
const intakeCoachProfileKey = 'intake.coachProfile.v1';

const intakeMaxStoredResults = 24;

/// A test that was started and not finished. Saved on every answer.
final class IntakeDraft {
  const IntakeDraft({
    required this.id,
    required this.locale,
    required this.startedAt,
    required this.updatedAt,
    required this.moduleIndex,
    required this.skipped,
    required this.answers,
  });

  factory IntakeDraft.start({
    required String locale,
    required DateTime now,
    String? id,
  }) {
    final stamp = now.toUtc();
    return IntakeDraft(
      id: id ?? 'i${stamp.microsecondsSinceEpoch.toRadixString(16)}',
      locale: intakeProfileLocale(locale),
      startedAt: stamp,
      updatedAt: stamp,
      moduleIndex: 0,
      skipped: const {},
      answers: const IntakeAnswers(),
    );
  }

  final String id;
  final String locale;
  final DateTime startedAt;
  final DateTime updatedAt;
  final int moduleIndex;
  final Set<IntakeModule> skipped;
  final IntakeAnswers answers;

  IntakeModule get module =>
      IntakeModule.values[moduleIndex.clamp(0, IntakeModule.values.length - 1)];

  bool get isFirst => moduleIndex <= 0;
  bool get isLast => moduleIndex >= IntakeModule.values.length - 1;

  IntakeDraft copyWith({
    DateTime? updatedAt,
    int? moduleIndex,
    Set<IntakeModule>? skipped,
    IntakeAnswers? answers,
  }) => IntakeDraft(
    id: id,
    locale: locale,
    startedAt: startedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    moduleIndex: moduleIndex ?? this.moduleIndex,
    skipped: skipped ?? this.skipped,
    answers: answers ?? this.answers,
  );

  IntakeDraft edited(IntakeAnswers answers, DateTime now) => copyWith(
    answers: answers,
    skipped: {...this.skipped}..remove(module),
    updatedAt: now.toUtc(),
  );

  IntakeDraft moved(int delta, DateTime now) => copyWith(
    moduleIndex: (moduleIndex + delta).clamp(0, IntakeModule.values.length - 1),
    updatedAt: now.toUtc(),
  );

  IntakeDraft skipping(DateTime now) => copyWith(
    answers: answers.cleared(module),
    skipped: {...skipped, module},
    moduleIndex: (moduleIndex + 1).clamp(0, IntakeModule.values.length - 1),
    updatedAt: now.toUtc(),
  );

  Map<String, Object?> toJson() => {
    'version': 1,
    'id': id,
    'locale': locale,
    'startedAt': startedAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'moduleIndex': moduleIndex,
    'skipped': [
      for (final module in IntakeModule.values)
        if (skipped.contains(module)) module.name,
    ],
    'answers': answers.toJson(),
  };

  static IntakeDraft? tryParse(Object? json) {
    if (json is! Map) return null;
    final map = json.cast<Object?, Object?>();
    if (map['version'] != 1) return null;
    final id = map['id'];
    final locale = map['locale'];
    if (id is! String || id.isEmpty) return null;
    if (locale is! String || (locale != 'tr' && locale != 'en')) return null;
    final startedAt = DateTime.tryParse('${map['startedAt']}')?.toUtc();
    final updatedAt = DateTime.tryParse('${map['updatedAt']}')?.toUtc();
    final index = map['moduleIndex'];
    if (startedAt == null || updatedAt == null || index is! num) return null;
    final skipped = <IntakeModule>{};
    final rawSkipped = map['skipped'];
    if (rawSkipped is List) {
      for (final item in rawSkipped) {
        for (final module in IntakeModule.values) {
          if (module.name == item) skipped.add(module);
        }
      }
    }
    return IntakeDraft(
      id: id,
      locale: locale,
      startedAt: startedAt,
      updatedAt: updatedAt,
      moduleIndex: index.toInt().clamp(0, IntakeModule.values.length - 1),
      skipped: skipped,
      answers: IntakeAnswers.fromJson(map['answers']),
    );
  }
}

/// One finished assessment, oldest records first in the history list.
final class IntakeResult {
  const IntakeResult({
    required this.id,
    required this.completedAt,
    required this.locale,
    required this.answers,
    required this.scores,
    required this.narrative,
    required this.profile,
  });

  final String id;
  final DateTime completedAt;
  final String locale;
  final IntakeAnswers answers;
  final IntakeScores scores;
  final IntakeNarrative? narrative;
  final IntakeCoachProfile profile;

  IntakeResult copyWith({
    IntakeNarrative? narrative,
    IntakeCoachProfile? profile,
    bool clearNarrative = false,
  }) => IntakeResult(
    id: id,
    completedAt: completedAt,
    locale: locale,
    answers: answers,
    scores: scores,
    narrative: clearNarrative ? null : narrative ?? this.narrative,
    profile: profile ?? this.profile,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'completedAt': completedAt.toUtc().toIso8601String(),
    'locale': locale,
    'answers': answers.toJson(),
    'scores': scores.toJson(),
    'narrative': narrative?.toJson(),
    'profile': profile.toJson(),
  };

  static IntakeResult? tryParse(Object? json) {
    if (json is! Map) return null;
    final map = json.cast<Object?, Object?>();
    final id = map['id'];
    final locale = map['locale'];
    final completedAt = DateTime.tryParse('${map['completedAt']}')?.toUtc();
    if (id is! String || id.isEmpty || completedAt == null) return null;
    if (locale is! String || (locale != 'tr' && locale != 'en')) return null;
    final answers = IntakeAnswers.fromJson(map['answers']);
    final scores =
        IntakeScores.tryParse(map['scores']) ?? IntakeScores.compute(answers);
    final profile = IntakeCoachProfile.tryParse(map['profile']);
    if (profile == null) return null;
    return IntakeResult(
      id: id,
      completedAt: completedAt,
      locale: locale,
      answers: answers,
      scores: scores,
      narrative: map['narrative'] == null
          ? null
          : IntakeNarrative.tryParse(map['narrative']),
      profile: profile,
    );
  }
}

final class IntakeSnapshot {
  const IntakeSnapshot({this.draft, this.results = const [], this.profile});

  final IntakeDraft? draft;

  /// Oldest first.
  final List<IntakeResult> results;
  final IntakeCoachProfile? profile;

  bool get completed => results.isNotEmpty;
  IntakeResult? get latest => results.isEmpty ? null : results.last;

  IntakeSnapshot copyWith({
    IntakeDraft? draft,
    bool clearDraft = false,
    List<IntakeResult>? results,
    IntakeCoachProfile? profile,
    bool clearProfile = false,
  }) => IntakeSnapshot(
    draft: clearDraft ? null : draft ?? this.draft,
    results: results ?? this.results,
    profile: clearProfile ? null : profile ?? this.profile,
  );
}
