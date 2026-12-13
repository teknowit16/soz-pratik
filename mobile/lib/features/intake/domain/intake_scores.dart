import 'intake_answers.dart';
import 'intake_ids.dart';

/// Local, deterministic scores. The results screen always shows these.
/// The AI narrative is added beside them and never replaces them.
///
/// Formulas are the comments on [IntakeScores.compute]. Unanswered items are
/// omitted, not treated as zero.
final class IntakeScores {
  const IntakeScores({
    required this.severity,
    required this.severityBest,
    required this.severityWorst,
    required this.variability,
    required this.speechPercent,
    required this.clutteringPercent,
    required this.avoidance,
    required this.avoidanceMean,
    required this.anxiety,
    required this.anxietyIndex,
    required this.phq2,
    required this.gad2,
    required this.impactPercent,
    required this.situations,
    required this.goals,
    required this.techniques,
    required this.flags,
    required this.weeklyTarget,
    required this.startLevel,
    required this.priorities,
    required this.needsReferral,
    required this.highDistress,
    required this.sampleRating,
    required this.readingRate,
    required this.spontaneousRate,
  });

  /// Camperdown-style 0–8 for a typical week, or the sample rating when the
  /// typical week was left blank.
  final int? severity;
  final int? severityBest;
  final int? severityWorst;

  /// Worst week minus best week, never negative. Null if either is missing.
  final int? variability;

  /// Mean of answered speech items, scaled 0–100.
  final int? speechPercent;

  /// Mean of answered cluttering items, scaled 0–100.
  final int? clutteringPercent;
  final IntakeBand? avoidance;

  /// Mean of answered avoidance items, 0–3.
  final double? avoidanceMean;
  final IntakeBand? anxiety;

  /// 0–1 blend of the original feeling items and GAD-2. See [compute].
  final double? anxietyIndex;

  /// PHQ-2 sum, 0–6, only when both public-domain items were answered.
  final int? phq2;

  /// GAD-2 sum, 0–6, only when both items were answered.
  final int? gad2;
  final int? impactPercent;
  final List<IntakeSituation> situations;
  final List<IntakeGoal> goals;
  final List<IntakeTechnique> techniques;
  final List<IntakeFlag> flags;
  final int weeklyTarget;
  final int startLevel;
  final List<IntakePriority> priorities;

  /// Gentle medical-review hint. Includes a sudden change, which has no
  /// coach-profile flag of its own.
  final bool needsReferral;
  final bool highDistress;
  final int? sampleRating;
  final double? readingRate;
  final double? spontaneousRate;

  int get startGalaxy => intakeGalaxyForLevel(startLevel);

  bool get phqSuggestsConversation => phq2 != null && phq2! >= 3;
  bool get gadSuggestsConversation => gad2 != null && gad2! >= 3;

  factory IntakeScores.compute(IntakeAnswers answers) {
    final speechValues = answers.speech.values.toList();
    final speechMean = _mean(speechValues);
    final clutterValues = answers.clutter.values.toList();
    final clutterMean = _mean(clutterValues);
    final clutterHits = answers.clutter.values
        .where((score) => score >= 2)
        .length;
    final avoidanceMean = _mean(answers.avoidance.values);
    final avoidance = _band(avoidanceMean);

    final feelingParts = <int>[
      if (answers.feelings[FeelingItem.anxiety] case final score?) score,
      if (answers.feelings[FeelingItem.negativeEvaluation] case final score?)
        score,
      if (answers.feelings[FeelingItem.shame] case final score?) score,
      // High self-efficacy lowers the index.
      if (answers.feelings[FeelingItem.selfEfficacy] case final score?)
        3 - score,
    ];
    final feelingMean = _mean(feelingParts);
    final gad = _pair(answers.gadNervous, answers.gadControl);
    final phq = _pair(answers.phqInterest, answers.phqMood);
    final anxietyIndex = _anxietyIndex(feelingMean, gad);
    final anxiety = _indexBand(anxietyIndex);
    final shame = answers.feelings[FeelingItem.shame];
    final highDistress =
        (phq != null && phq >= 3) ||
        (gad != null && gad >= 3) ||
        anxiety == IntakeBand.high ||
        shame == 3;

    final severity = answers.severityTypical ?? answers.sampleRating;
    final variability =
        answers.severityBest == null || answers.severityWorst == null
        ? null
        : (answers.severityWorst! - answers.severityBest!).clamp(0, 8).toInt();

    final situations = _topSituations(answers.situations);
    final goals = [
      for (final goal in IntakeGoal.values)
        if (answers.goals.contains(goal)) goal,
    ].take(intakeMaxGoals).toList();

    final clutteringFlag = clutterHits >= 2;
    // Unknown speech behaviour is not "little stuttering". Dominance needs
    // a low answered mean so a skipped speech module cannot hide it.
    final clutteringDominant =
        clutteringFlag && speechMean != null && speechMean < 1.5;
    final blocks = answers.speech[SpeechItem.blocks] ?? 0;
    final tension = answers.speech[SpeechItem.tension] ?? 0;
    final techniques = _techniques(
      clutteringDominant: clutteringDominant,
      severity: severity ?? 0,
      blocks: blocks,
      tension: tension,
      avoidance: avoidance,
      anxiety: anxiety,
    );

    final flags = <IntakeFlag>[];
    void addFlag(bool when, IntakeFlag flag) {
      if (when && flags.length < intakeMaxFlags) flags.add(flag);
    }

    // Medical flags first so a full screen does not drop them.
    addFlag(
      answers.redFlags.contains(IntakeRedFlag.neurological),
      IntakeFlag.neurologicalEvent,
    );
    addFlag(
      answers.redFlags.contains(IntakeRedFlag.medication),
      IntakeFlag.medicationChange,
    );
    addFlag(
      answers.onset == OnsetAge.adulthood ||
          answers.redFlags.contains(IntakeRedFlag.adultOnset),
      IntakeFlag.adultOnset,
    );
    addFlag(highDistress, IntakeFlag.highDistress);
    addFlag(clutteringFlag, IntakeFlag.clutteringSigns);
    addFlag(
      answers.support == IntakeSupport.none && answers.currentSlp == false,
      IntakeFlag.noCurrentSupport,
    );

    final needsReferral =
        answers.onset == OnsetAge.adulthood || answers.redFlags.isNotEmpty;
    final speechPercent = _percent(speechMean, 3);
    final startLevel = _startLevel(
      clutteringDominant: clutteringDominant,
      therapy: answers.therapy,
      severity: severity ?? 0,
      avoidance: avoidance,
    );

    final priorities = <IntakePriority>[];
    void addPriority(bool when, IntakePriority priority) {
      if (when && priorities.length < 4) priorities.add(priority);
    }

    addPriority(needsReferral, IntakePriority.referral);
    addPriority(clutteringDominant, IntakePriority.rate);
    addPriority(
      (severity ?? 0) >= 4 || (speechPercent ?? 0) >= 50,
      IntakePriority.restructuring,
    );
    addPriority(
      avoidance == IntakeBand.high || avoidance == IntakeBand.moderate,
      IntakePriority.avoidance,
    );
    addPriority(
      anxiety == IntakeBand.high ||
          anxiety == IntakeBand.moderate ||
          highDistress,
      IntakePriority.feelings,
    );
    addPriority(
      flags.contains(IntakeFlag.noCurrentSupport),
      IntakePriority.support,
    );
    addPriority(priorities.isEmpty, IntakePriority.foundations);

    return IntakeScores(
      severity: severity,
      severityBest: answers.severityBest,
      severityWorst: answers.severityWorst,
      variability: variability,
      speechPercent: speechPercent,
      clutteringPercent: _percent(clutterMean, 3),
      avoidance: avoidance,
      avoidanceMean: _round2(avoidanceMean),
      anxiety: anxiety,
      anxietyIndex: _round2(anxietyIndex),
      phq2: phq,
      gad2: gad,
      impactPercent: _percent(_mean(answers.impact.values), 3),
      situations: situations,
      goals: goals,
      techniques: techniques,
      flags: flags,
      weeklyTarget: _weeklyTarget(answers.readiness, highDistress),
      startLevel: startLevel,
      priorities: priorities,
      needsReferral: needsReferral,
      highDistress: highDistress,
      sampleRating: answers.sampleRating,
      readingRate: answers.readingRate,
      spontaneousRate: answers.spontaneousRate,
    );
  }

  Map<String, Object?> toJson() => {
    'severity': severity,
    'severityBest': severityBest,
    'severityWorst': severityWorst,
    'variability': variability,
    'speechPercent': speechPercent,
    'clutteringPercent': clutteringPercent,
    'avoidance': avoidance?.name,
    'avoidanceMean': avoidanceMean,
    'anxiety': anxiety?.name,
    'anxietyIndex': anxietyIndex,
    'phq2': phq2,
    'gad2': gad2,
    'impactPercent': impactPercent,
    'situations': [for (final item in situations) item.name],
    'goals': [for (final item in goals) item.name],
    'techniques': [for (final item in techniques) item.name],
    'flags': [for (final item in flags) item.name],
    'weeklyTarget': weeklyTarget,
    'startLevel': startLevel,
    'priorities': [for (final item in priorities) item.name],
    'needsReferral': needsReferral,
    'highDistress': highDistress,
    'sampleRating': sampleRating,
    'readingRate': readingRate,
    'spontaneousRate': spontaneousRate,
  };

  /// Null when the snapshot is missing the fields a result must keep.
  static IntakeScores? tryParse(Object? json) {
    if (json is! Map) return null;
    final map = json.cast<Object?, Object?>();
    final target = map['weeklyTarget'];
    final level = map['startLevel'];
    if (target is! num || !intakeWeeklyTargets.contains(target.toInt())) {
      return null;
    }
    if (level is! num) return null;
    final start = level.toInt();
    if (start < intakeMinLevel || start > intakeMaxLevel) return null;
    final severity = _optionalScore(map['severity'], 8);
    if (map['severity'] != null && severity == null) return null;
    return IntakeScores(
      severity: severity,
      severityBest: _optionalScore(map['severityBest'], 8),
      severityWorst: _optionalScore(map['severityWorst'], 8),
      variability: _optionalScore(map['variability'], 8),
      speechPercent: _optionalScore(map['speechPercent'], 100),
      clutteringPercent: _optionalScore(map['clutteringPercent'], 100),
      avoidance: _bandNamed(map['avoidance']),
      avoidanceMean: _optionalUnit(map['avoidanceMean'], 3),
      anxiety: _bandNamed(map['anxiety']),
      anxietyIndex: _optionalUnit(map['anxietyIndex'], 1),
      phq2: _optionalScore(map['phq2'], 6),
      gad2: _optionalScore(map['gad2'], 6),
      impactPercent: _optionalScore(map['impactPercent'], 100),
      situations: _namedList(
        IntakeSituation.values,
        map['situations'],
        intakeMaxSituations,
      ),
      goals: _namedList(IntakeGoal.values, map['goals'], intakeMaxGoals),
      techniques: _namedList(
        IntakeTechnique.values,
        map['techniques'],
        intakeMaxTechniques,
      ),
      flags: _namedList(IntakeFlag.values, map['flags'], intakeMaxFlags),
      weeklyTarget: target.toInt(),
      startLevel: start,
      priorities: _namedList(IntakePriority.values, map['priorities'], 4),
      needsReferral: map['needsReferral'] == true,
      highDistress: map['highDistress'] == true,
      sampleRating: _optionalScore(map['sampleRating'], 8),
      readingRate: _optionalRate(map['readingRate']),
      spontaneousRate: _optionalRate(map['spontaneousRate']),
    );
  }
}

double? _mean(Iterable<int> values) {
  final list = values.toList();
  if (list.isEmpty) return null;
  return list.reduce((a, b) => a + b) / list.length;
}

double? _round2(double? value) =>
    value == null ? null : (value * 100).round() / 100;

int? _percent(double? mean, int scaleMax) =>
    mean == null ? null : (mean / scaleMax * 100).round();

int? _pair(int? first, int? second) =>
    first == null || second == null ? null : first + second;

/// Below 1 is low, below 2 is moderate, otherwise high.
IntakeBand? _band(double? mean) {
  if (mean == null) return null;
  if (mean < 1) return IntakeBand.low;
  if (mean < 2) return IntakeBand.moderate;
  return IntakeBand.high;
}

/// 60% original items (0–3, self-efficacy reversed) and 40% GAD-2 (0–6)
/// when both exist. Either source alone fills the index.
double? _anxietyIndex(double? feelingMean, int? gad) {
  if (feelingMean != null && gad != null) {
    return 0.6 * (feelingMean / 3) + 0.4 * (gad / 6);
  }
  if (feelingMean != null) return feelingMean / 3;
  if (gad != null) return gad / 6;
  return null;
}

/// Below 0.34 is low, below 0.67 is moderate, otherwise high.
IntakeBand? _indexBand(double? index) {
  if (index == null) return null;
  if (index < 0.34) return IntakeBand.low;
  if (index < 0.67) return IntakeBand.moderate;
  return IntakeBand.high;
}

/// Situations rated 3 or higher, hardest first, at most five.
/// Ties follow the contract order.
List<IntakeSituation> _topSituations(Map<IntakeSituation, int> ratings) {
  final ranked =
      [
        for (final entry in ratings.entries)
          if (entry.value >= 3) entry,
      ]..sort((a, b) {
        final byScore = b.value.compareTo(a.value);
        if (byScore != 0) return byScore;
        return IntakeSituation.values.indexOf(a.key) -
            IntakeSituation.values.indexOf(b.key);
      });
  return [for (final entry in ranked.take(intakeMaxSituations)) entry.key];
}

/// Speech-restructuring skills lead, because that is where the adult
/// evidence is strongest. Avoidance and anxiety take the remaining slots.
/// A cluttering-dominant profile (cluttering signs, little stuttering
/// behaviour) starts with rate and phrasing instead.
List<IntakeTechnique> _techniques({
  required bool clutteringDominant,
  required int severity,
  required int blocks,
  required int tension,
  required IntakeBand? avoidance,
  required IntakeBand? anxiety,
}) {
  final picked = <IntakeTechnique>[];
  void add(IntakeTechnique technique) {
    if (picked.length >= intakeMaxTechniques || picked.contains(technique)) {
      return;
    }
    picked.add(technique);
  }

  if (clutteringDominant) {
    add(IntakeTechnique.rateControl);
    add(IntakeTechnique.pausing);
    add(IntakeTechnique.prolongedSpeech);
    add(IntakeTechnique.easyOnset);
    return picked;
  }

  final heavy = severity >= 5 || blocks >= 2 || tension >= 2;
  if (heavy) {
    add(IntakeTechnique.easyOnset);
    add(IntakeTechnique.lightContact);
  } else {
    add(IntakeTechnique.easyOnset);
    add(IntakeTechnique.pausing);
  }
  if (avoidance == IntakeBand.high) add(IntakeTechnique.desensitization);
  if (anxiety == IntakeBand.high) {
    add(IntakeTechnique.cognitiveRestructuring);
  }
  if (avoidance == IntakeBand.high) add(IntakeTechnique.voluntaryStuttering);
  if (avoidance == IntakeBand.moderate) add(IntakeTechnique.selfDisclosure);
  if (anxiety == IntakeBand.moderate) {
    add(IntakeTechnique.cognitiveRestructuring);
  }
  if (heavy) add(IntakeTechnique.prolongedSpeech);
  add(IntakeTechnique.lightContact);
  add(IntakeTechnique.pausing);
  add(IntakeTechnique.desensitization);
  return picked;
}

/// Someone who already had therapy and whose main load is avoidance can
/// start in the courage galaxy. A cluttering-dominant profile starts at
/// rate steps. Otherwise higher typical severity starts at easy onset,
/// and everyone else starts at the beginning.
int _startLevel({
  required bool clutteringDominant,
  required TherapyHistory? therapy,
  required int severity,
  required IntakeBand? avoidance,
}) {
  if (clutteringDominant) return 12;
  final hadTherapy =
      therapy == TherapyHistory.past || therapy == TherapyHistory.current;
  if (hadTherapy && avoidance == IntakeBand.high && severity <= 4) return 21;
  if (hadTherapy && severity >= 5) return 11;
  if (severity >= 4) return 6;
  return 1;
}

/// Distress caps the suggestion at 50 minutes so the first week stays kind.
/// Precontemplation stays at the smallest target even then.
int _weeklyTarget(IntakeReadiness? readiness, bool distress) {
  final base = switch (readiness) {
    IntakeReadiness.precontemplation => 30,
    IntakeReadiness.contemplation || null => 50,
    IntakeReadiness.preparation => 70,
    IntakeReadiness.action => 90,
    IntakeReadiness.maintenance => 105,
  };
  if (!distress || base <= 30) return base;
  return 50;
}

int? _optionalScore(Object? raw, int max) {
  if (raw == null) return null;
  if (raw is! num) return null;
  final value = raw.toInt();
  if (value < 0 || value > max) return null;
  return value;
}

double? _optionalUnit(Object? raw, num max) {
  if (raw == null) return null;
  if (raw is! num) return null;
  final value = raw.toDouble();
  if (!value.isFinite || value < 0 || value > max) return null;
  return (value * 100).round() / 100;
}

double? _optionalRate(Object? raw) {
  if (raw == null) return null;
  if (raw is! num) return null;
  final value = raw.toDouble();
  if (!value.isFinite || value <= 0 || value > 600) return null;
  return (value * 10).round() / 10;
}

IntakeBand? _bandNamed(Object? raw) {
  if (raw == null) return null;
  if (raw is! String) return null;
  for (final band in IntakeBand.values) {
    if (band.name == raw) return band;
  }
  return null;
}

List<T> _namedList<T extends Enum>(List<T> values, Object? raw, int max) {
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
