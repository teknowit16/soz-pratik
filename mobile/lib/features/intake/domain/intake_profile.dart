import 'package:soz_pratik/features/coach/domain/learner_profile.dart';

import 'intake_ids.dart';
import 'intake_safety.dart';
import 'intake_scores.dart';

/// `intake.coachProfile.v1`. Field names and enum strings are the contract.
final class IntakeCoachProfile {
  const IntakeCoachProfile({
    required this.updatedAt,
    required this.locale,
    required this.severity,
    required this.situations,
    required this.avoidance,
    required this.anxiety,
    required this.goals,
    required this.techniques,
    required this.flags,
    required this.summary,
  });

  final DateTime updatedAt;
  final String locale;
  final int? severity;
  final List<IntakeSituation> situations;
  final IntakeBand? avoidance;
  final IntakeBand? anxiety;
  final List<IntakeGoal> goals;
  final List<IntakeTechnique> techniques;
  final List<IntakeFlag> flags;
  final String summary;

  factory IntakeCoachProfile.fromScores({
    required IntakeScores scores,
    required DateTime updatedAt,
    required String locale,
    required String summary,
  }) => IntakeCoachProfile(
    updatedAt: updatedAt.toUtc(),
    locale: intakeProfileLocale(locale),
    severity: scores.severity,
    situations: scores.situations.take(intakeMaxSituations).toList(),
    avoidance: scores.avoidance,
    anxiety: scores.anxiety,
    goals: scores.goals.take(intakeMaxGoals).toList(),
    techniques: scores.techniques.take(intakeMaxTechniques).toList(),
    flags: scores.flags.take(intakeMaxFlags).toList(),
    summary: cleanIntakeSummary(summary),
  );

  IntakeCoachProfile copyWith({String? summary, DateTime? updatedAt}) =>
      IntakeCoachProfile(
        updatedAt: updatedAt ?? this.updatedAt,
        locale: locale,
        severity: severity,
        situations: situations,
        avoidance: avoidance,
        anxiety: anxiety,
        goals: goals,
        techniques: techniques,
        flags: flags,
        summary: summary == null ? this.summary : cleanIntakeSummary(summary),
      );

  /// The document the coach reads. [LearnerProfile.toJson] is the writer
  /// contract: every key, no extras, and a timestamp with seconds.
  Map<String, Object?> toJson() => LearnerProfile(
    updatedAt: updatedAt,
    locale: locale,
    severity: severity,
    situations: [for (final item in situations) item.name],
    avoidance: avoidance?.name,
    anxiety: anxiety?.name,
    goals: [for (final item in goals) item.name],
    techniques: [for (final item in techniques) item.name],
    flags: [for (final item in flags) item.name],
    summary: summary,
  ).toJson();

  /// Null when the document is not version 1 or a required field is unusable.
  /// Unknown list entries are dropped. An out-of-range severity rejects the
  /// whole document rather than being quietly rewritten.
  static IntakeCoachProfile? tryParse(Object? json) {
    if (json is! Map) return null;
    final map = json.cast<Object?, Object?>();
    if (map['version'] != 1) return null;
    final locale = map['locale'];
    if (locale is! String || (locale != 'tr' && locale != 'en')) return null;
    final updatedAt = DateTime.tryParse('${map['updatedAt']}')?.toUtc();
    if (updatedAt == null) return null;
    final severityRaw = map['severity'];
    int? severity;
    if (severityRaw != null) {
      if (severityRaw is! num) return null;
      severity = severityRaw.toInt();
      if (severity < 0 || severity > 8) return null;
    }
    final summary = map['summary'];
    if (summary is! String) return null;
    final cleaned = cleanIntakeSummary(summary);
    if (cleaned.length < 20) return null;
    final avoidance = _band(map['avoidance']);
    if (map['avoidance'] != null && avoidance == null) return null;
    final anxiety = _band(map['anxiety']);
    if (map['anxiety'] != null && anxiety == null) return null;
    return IntakeCoachProfile(
      updatedAt: updatedAt,
      locale: locale,
      severity: severity,
      situations: _list(
        IntakeSituation.values,
        map['situations'],
        intakeMaxSituations,
      ),
      avoidance: avoidance,
      anxiety: anxiety,
      goals: _list(IntakeGoal.values, map['goals'], intakeMaxGoals),
      techniques: _list(
        IntakeTechnique.values,
        map['techniques'],
        intakeMaxTechniques,
      ),
      flags: _list(IntakeFlag.values, map['flags'], intakeMaxFlags),
      summary: cleaned,
    );
  }
}

String intakeProfileLocale(String languageCode) =>
    languageCode.toLowerCase() == 'tr' ? 'tr' : 'en';

/// Plain single-line text, capped at 600 characters. Used for both the
/// local summary and a model summary before it is stored.
String cleanIntakeSummary(String raw) {
  final cleaned = raw
      .replaceAll(RegExp(r'[\u0000-\u001F\u007F]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  final chars = cleaned.runes.toList();
  if (chars.length <= intakeSummaryMaxChars) return cleaned;
  return '${String.fromCharCodes(chars.take(intakeSummaryMaxChars - 1))}…';
}

/// A model summary may be stored only when it cannot smuggle contact
/// details or a crisis statement into the coach profile.
bool acceptsModelSummary(String summary) {
  if (summary.contains('@')) return false;
  if (RegExp(r'\d{8,}').hasMatch(summary)) return false;
  if (intakeTextHasRisk(summary)) return false;
  return cleanIntakeSummary(summary).length >= 20;
}

IntakeBand? _band(Object? raw) {
  if (raw == null) return null;
  if (raw is! String) return null;
  for (final band in IntakeBand.values) {
    if (band.name == raw) return band;
  }
  return null;
}

List<T> _list<T extends Enum>(List<T> values, Object? raw, int max) {
  if (raw is! List) return const [];
  final parsed = <T>[];
  for (final item in raw) {
    if (item is! String) continue;
    for (final value in values) {
      if (value.name == item && !parsed.contains(value)) {
        parsed.add(value);
        break;
      }
    }
    if (parsed.length == max) break;
  }
  return parsed;
}
