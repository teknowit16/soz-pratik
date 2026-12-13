import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/features/intake/domain/intake_answers.dart';
import 'package:soz_pratik/features/intake/domain/intake_ids.dart';
import 'package:soz_pratik/features/intake/domain/intake_profile.dart';
import 'package:soz_pratik/features/intake/domain/intake_safety.dart';
import 'package:soz_pratik/features/intake/domain/intake_scores.dart';
import 'package:soz_pratik/features/intake/domain/intake_syllables.dart';

void main() {
  test('an empty answer set stays empty instead of inventing zeros', () {
    final scores = IntakeScores.compute(const IntakeAnswers());
    expect(scores.severity, isNull);
    expect(scores.speechPercent, isNull);
    expect(scores.clutteringPercent, isNull);
    expect(scores.avoidance, isNull);
    expect(scores.anxiety, isNull);
    expect(scores.phq2, isNull);
    expect(scores.gad2, isNull);
    expect(scores.impactPercent, isNull);
    expect(scores.situations, isEmpty);
    expect(scores.goals, isEmpty);
    expect(scores.flags, isEmpty);
    expect(scores.needsReferral, isFalse);
    expect(scores.highDistress, isFalse);
    expect(scores.weeklyTarget, 50);
    expect(scores.startLevel, 1);
    expect(scores.startGalaxy, 1);
    expect(scores.priorities, [IntakePriority.foundations]);
    expect(scores.techniques, [
      IntakeTechnique.easyOnset,
      IntakeTechnique.pausing,
      IntakeTechnique.lightContact,
      IntakeTechnique.desensitization,
    ]);
  });

  test('answered zeros count, skipped items do not', () {
    final scores = IntakeScores.compute(
      const IntakeAnswers(
        speech: {SpeechItem.repetitions: 0, SpeechItem.blocks: 0},
      ),
    );
    expect(scores.speechPercent, 0);
  });

  test('speech and cluttering means scale to 0–100', () {
    final scores = IntakeScores.compute(
      const IntakeAnswers(
        speech: {
          SpeechItem.repetitions: 0,
          SpeechItem.prolongations: 1,
          SpeechItem.blocks: 2,
          SpeechItem.tension: 3,
        },
        clutter: {
          ClutterItem.rate: 3,
          ClutterItem.collapsing: 3,
          ClutterItem.understanding: 3,
          ClutterItem.awareness: 3,
        },
      ),
    );
    expect(scores.speechPercent, 50);
    expect(scores.clutteringPercent, 100);
  });

  test('avoidance bands break at 1 and 2', () {
    IntakeBand? band(List<int> values) => IntakeScores.compute(
      IntakeAnswers(
        avoidance: {
          for (final (index, value) in values.indexed)
            AvoidanceItem.values[index]: value,
        },
      ),
    ).avoidance;

    expect(band([0, 0, 0, 0, 0]), IntakeBand.low);
    expect(band([0, 1, 1, 1, 1]), IntakeBand.low);
    expect(band([1, 1, 1, 1, 1]), IntakeBand.moderate);
    expect(band([1, 1, 1, 1, 2]), IntakeBand.moderate);
    expect(band([2, 2, 2, 2, 2]), IntakeBand.high);
  });

  test('feeling items and GAD-2 blend, and self-efficacy is reversed', () {
    IntakeScores feelings(Map<FeelingItem, int> items, {int? gad}) =>
        IntakeScores.compute(
          IntakeAnswers(feelings: items, gadNervous: gad, gadControl: gad),
        );

    expect(feelings({FeelingItem.anxiety: 1}).anxiety, IntakeBand.low);
    expect(feelings({FeelingItem.anxiety: 2}).anxiety, IntakeBand.moderate);
    expect(feelings({FeelingItem.selfEfficacy: 3}).anxiety, IntakeBand.low);
    expect(feelings({FeelingItem.selfEfficacy: 0}).anxiety, IntakeBand.high);
    expect(feelings({}, gad: 0).anxiety, IntakeBand.low);
    expect(feelings({}, gad: 2).anxiety, IntakeBand.moderate);
    expect(feelings({}, gad: 3).anxiety, IntakeBand.high);

    final blended = feelings({FeelingItem.selfEfficacy: 3}, gad: 3);
    expect(blended.anxietyIndex, 0.4);
    expect(blended.anxiety, IntakeBand.moderate);

    final worriedButCalmScreen = feelings({FeelingItem.anxiety: 3}, gad: 0);
    expect(worriedButCalmScreen.anxietyIndex, 0.6);
    expect(worriedButCalmScreen.anxiety, IntakeBand.moderate);
  });

  test('PHQ-2 and GAD-2 need both items and use the public cutoff of 3', () {
    final half = IntakeScores.compute(
      const IntakeAnswers(phqInterest: 3, gadNervous: 3),
    );
    expect(half.phq2, isNull);
    expect(half.gad2, isNull);
    expect(half.highDistress, isFalse);

    final positive = IntakeScores.compute(
      const IntakeAnswers(
        phqInterest: 2,
        phqMood: 1,
        gadNervous: 1,
        gadControl: 1,
      ),
    );
    expect(positive.phq2, 3);
    expect(positive.gad2, 2);
    expect(positive.phqSuggestsConversation, isTrue);
    expect(positive.gadSuggestsConversation, isFalse);
    expect(positive.highDistress, isTrue);
    expect(positive.flags, contains(IntakeFlag.highDistress));
  });

  test('shame at the top of the scale is high distress on its own', () {
    final scores = IntakeScores.compute(
      const IntakeAnswers(feelings: {FeelingItem.shame: 3}),
    );
    expect(scores.anxiety, IntakeBand.high);
    expect(scores.highDistress, isTrue);
  });

  test('Camperdown typical week leads, and the sample fills a blank', () {
    final both = IntakeScores.compute(
      const IntakeAnswers(severityTypical: 5, sampleRating: 1),
    );
    expect(both.severity, 5);

    final sampleOnly = IntakeScores.compute(
      const IntakeAnswers(sampleRating: 3),
    );
    expect(sampleOnly.severity, 3);

    final spread = IntakeScores.compute(
      const IntakeAnswers(severityBest: 2, severityWorst: 7),
    );
    expect(spread.variability, 5);

    final reversed = IntakeScores.compute(
      const IntakeAnswers(severityBest: 6, severityWorst: 4),
    );
    expect(reversed.variability, 0);
    expect(
      IntakeScores.compute(const IntakeAnswers(severityBest: 2)).variability,
      isNull,
    );
  });

  test(
    'situations at 3 or more are kept, hardest first, ties by contract order',
    () {
      final scores = IntakeScores.compute(
        const IntakeAnswers(
          situations: {
            IntakeSituation.phone: 2,
            IntakeSituation.shopping: 5,
            IntakeSituation.meetings: 5,
            IntakeSituation.introductions: 8,
            IntakeSituation.reading: 8,
            IntakeSituation.school: 8,
            IntakeSituation.family: 8,
            IntakeSituation.friends: 8,
            IntakeSituation.ordering: 3,
          },
        ),
      );
      expect(scores.situations, [
        IntakeSituation.introductions,
        IntakeSituation.family,
        IntakeSituation.friends,
        IntakeSituation.school,
        IntakeSituation.reading,
      ]);
      expect(scores.situations, isNot(contains(IntakeSituation.phone)));
    },
  );

  test('goals keep contract order and stop at four', () {
    final scores = IntakeScores.compute(
      const IntakeAnswers(
        goals: {
          IntakeGoal.lessTension,
          IntakeGoal.phone,
          IntakeGoal.work,
          IntakeGoal.social,
          IntakeGoal.ordering,
          IntakeGoal.presentations,
        },
      ),
    );
    expect(scores.goals, [
      IntakeGoal.phone,
      IntakeGoal.work,
      IntakeGoal.social,
      IntakeGoal.ordering,
    ]);
  });

  test('medical flags come first and the list stops at four', () {
    final scores = IntakeScores.compute(
      const IntakeAnswers(
        onset: OnsetAge.adulthood,
        redFlags: {
          IntakeRedFlag.neurological,
          IntakeRedFlag.medication,
          IntakeRedFlag.adultOnset,
          IntakeRedFlag.suddenChange,
        },
        feelings: {FeelingItem.shame: 3},
        clutter: {ClutterItem.rate: 3, ClutterItem.collapsing: 3},
        speech: {SpeechItem.repetitions: 0},
        support: IntakeSupport.none,
        currentSlp: false,
      ),
    );
    expect(scores.flags, [
      IntakeFlag.neurologicalEvent,
      IntakeFlag.medicationChange,
      IntakeFlag.adultOnset,
      IntakeFlag.highDistress,
    ]);
    expect(scores.needsReferral, isTrue);
  });

  test('adult onset, cluttering and missing support flag on their own', () {
    final adult = IntakeScores.compute(
      const IntakeAnswers(onset: OnsetAge.adulthood),
    );
    expect(adult.flags, [IntakeFlag.adultOnset]);
    expect(adult.needsReferral, isTrue);

    final sudden = IntakeScores.compute(
      const IntakeAnswers(redFlags: {IntakeRedFlag.suddenChange}),
    );
    expect(sudden.flags, isEmpty);
    expect(sudden.needsReferral, isTrue);

    final supported = IntakeScores.compute(
      const IntakeAnswers(support: IntakeSupport.none, currentSlp: true),
    );
    expect(supported.flags, isNot(contains(IntakeFlag.noCurrentSupport)));

    final alone = IntakeScores.compute(
      const IntakeAnswers(support: IntakeSupport.none, currentSlp: false),
    );
    expect(alone.flags, [IntakeFlag.noCurrentSupport]);

    final unknownSlp = IntakeScores.compute(
      const IntakeAnswers(support: IntakeSupport.none),
    );
    expect(unknownSlp.flags, isEmpty);
  });

  test('cluttering dominance needs a low stuttering mean', () {
    final dominant = IntakeScores.compute(
      const IntakeAnswers(
        clutter: {ClutterItem.rate: 3, ClutterItem.collapsing: 2},
        speech: {SpeechItem.repetitions: 0, SpeechItem.blocks: 0},
      ),
    );
    expect(dominant.flags, contains(IntakeFlag.clutteringSigns));
    expect(dominant.startLevel, 12);
    expect(dominant.startGalaxy, 3);
    expect(dominant.techniques.first, IntakeTechnique.rateControl);

    final mixed = IntakeScores.compute(
      const IntakeAnswers(
        clutter: {ClutterItem.rate: 3, ClutterItem.awareness: 3},
        speech: {SpeechItem.blocks: 3, SpeechItem.tension: 3},
        severityTypical: 6,
      ),
    );
    expect(mixed.flags, contains(IntakeFlag.clutteringSigns));
    expect(mixed.startLevel, 6);
    expect(mixed.techniques, contains(IntakeTechnique.easyOnset));
    expect(mixed.techniques.first, isNot(IntakeTechnique.rateControl));

    final oneSign = IntakeScores.compute(
      const IntakeAnswers(clutter: {ClutterItem.rate: 3}),
    );
    expect(oneSign.flags, isNot(contains(IntakeFlag.clutteringSigns)));
    expect(oneSign.startLevel, 1);
  });

  test('starting level follows therapy, severity and avoidance', () {
    expect(
      IntakeScores.compute(const IntakeAnswers(severityTypical: 4)).startLevel,
      6,
    );
    expect(
      IntakeScores.compute(const IntakeAnswers(severityTypical: 3)).startLevel,
      1,
    );
    expect(
      IntakeScores.compute(
        const IntakeAnswers(
          therapy: TherapyHistory.past,
          severityTypical: 6,
          avoidance: {AvoidanceItem.situations: 3},
        ),
      ).startLevel,
      11,
    );
    expect(
      IntakeScores.compute(
        const IntakeAnswers(
          therapy: TherapyHistory.current,
          severityTypical: 4,
          avoidance: {
            AvoidanceItem.substitution: 3,
            AvoidanceItem.situations: 3,
          },
        ),
      ).startLevel,
      21,
    );
    expect(intakeLevelForTechnique(IntakeTechnique.easyOnset), 6);
    expect(intakeLevelForTechnique(IntakeTechnique.cognitiveRestructuring), 22);
    expect(intakeGalaxyForLevel(36), 8);
  });

  test('weekly target follows readiness and caps when distress is high', () {
    int target(IntakeReadiness? readiness, {bool distress = false}) =>
        IntakeScores.compute(
          IntakeAnswers(
            readiness: readiness,
            feelings: distress ? const {FeelingItem.shame: 3} : const {},
          ),
        ).weeklyTarget;

    expect(target(null), 50);
    expect(target(IntakeReadiness.precontemplation), 30);
    expect(target(IntakeReadiness.contemplation), 50);
    expect(target(IntakeReadiness.preparation), 70);
    expect(target(IntakeReadiness.action), 90);
    expect(target(IntakeReadiness.maintenance), 105);
    expect(target(IntakeReadiness.precontemplation, distress: true), 30);
    expect(target(IntakeReadiness.action, distress: true), 50);
    expect(target(IntakeReadiness.maintenance, distress: true), 50);
  });

  test('heavy speech keeps two technique slots for avoidance and anxiety', () {
    final scores = IntakeScores.compute(
      const IntakeAnswers(
        severityTypical: 7,
        speech: {SpeechItem.blocks: 3, SpeechItem.tension: 3},
        avoidance: {
          AvoidanceItem.substitution: 3,
          AvoidanceItem.situations: 3,
          AvoidanceItem.pretending: 3,
        },
        feelings: {FeelingItem.anxiety: 3, FeelingItem.shame: 3},
      ),
    );
    expect(scores.techniques, [
      IntakeTechnique.easyOnset,
      IntakeTechnique.lightContact,
      IntakeTechnique.desensitization,
      IntakeTechnique.cognitiveRestructuring,
    ]);
    expect(scores.priorities, contains(IntakePriority.restructuring));
    expect(scores.priorities, contains(IntakePriority.avoidance));
    expect(scores.weeklyTarget, 50);
  });

  test('skipping a module clears only that module', () {
    const original = IntakeAnswers(
      onset: OnsetAge.childhood,
      speech: {SpeechItem.blocks: 2},
      feelingsNote: 'notu tut',
    );
    final cleared = original.cleared(IntakeModule.speech);
    expect(cleared.speech, isEmpty);
    expect(cleared.onset, OnsetAge.childhood);
    expect(cleared.feelingsNote, 'notu tut');
    expect(original.cleared(IntakeModule.feelings).feelingsNote, isEmpty);
  });

  test('answer JSON drops unknown keys and out-of-range scores', () {
    final parsed = IntakeAnswers.fromJson({
      'onset': 'adulthood',
      'speech': {'blocks': 2, 'nope': 3, 'tension': 9},
      'situations': {'phone': 8, 'madeUp': 4},
      'goals': ['phone', 'nope', 'phone'],
      'languages': ['tr', 'xx'],
      'feelingsNote': '  merhaba  ',
      'severityTypical': 8.0,
      'readingRate': 0,
      'followupQuestions': ['Bir?', '', 'İki?', 'Üç?', 'Dört?'],
    });
    expect(parsed.onset, OnsetAge.adulthood);
    expect(parsed.speech, {SpeechItem.blocks: 2});
    expect(parsed.situations, {IntakeSituation.phone: 8});
    expect(parsed.goals, {IntakeGoal.phone});
    expect(parsed.languages, {'tr'});
    expect(parsed.feelingsNote, 'merhaba');
    expect(parsed.severityTypical, 8);
    expect(parsed.readingRate, isNull);
    expect(parsed.followupQuestions, ['Bir?', 'İki?', 'Üç?']);

    final again = IntakeAnswers.fromJson(parsed.toJson());
    expect(again.onset, parsed.onset);
    expect(again.speech, parsed.speech);
    expect(again.goals, parsed.goals);
  });

  test('scores round-trip and a broken snapshot is rejected', () {
    final scores = IntakeScores.compute(
      const IntakeAnswers(
        severityTypical: 4,
        readiness: IntakeReadiness.preparation,
      ),
    );
    final again = IntakeScores.tryParse(scores.toJson());
    expect(again?.severity, 4);
    expect(again?.weeklyTarget, 70);
    expect(again?.startLevel, 6);
    expect(IntakeScores.tryParse({'weeklyTarget': 70}), isNull);
    expect(IntakeScores.tryParse({...scores.toJson(), 'severity': 9}), isNull);
  });

  test('coach profile JSON matches the shared contract', () {
    final scores = IntakeScores.compute(
      const IntakeAnswers(
        severityTypical: 4,
        situations: {IntakeSituation.phone: 6},
        goals: {IntakeGoal.phone},
        feelingsNote: 'Ayşe 05321112233',
      ),
    );
    final profile = IntakeCoachProfile.fromScores(
      scores: scores,
      updatedAt: DateTime.utc(2026, 12, 14, 9),
      locale: 'tr',
      summary: 'Bu özet bir tanı değildir. Tipik hafta 4/8.',
    );
    final json = profile.toJson();
    expect(json.keys, [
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
    expect(json['version'], 1);
    expect(json['locale'], 'tr');
    expect(json['severity'], 4);
    expect(json['situations'], ['phone']);
    expect(json['goals'], ['phone']);
    expect(json['summary'], isNot(contains('Ayşe')));
    expect((json['summary'] as String).length, lessThanOrEqualTo(600));
    expect(json['updatedAt'], '2026-12-14T09:00:00.000Z');

    final parsed = IntakeCoachProfile.tryParse(json);
    expect(parsed?.severity, 4);
    expect(parsed?.situations, [IntakeSituation.phone]);
    expect(IntakeCoachProfile.tryParse({...json, 'version': 2}), isNull);
    expect(IntakeCoachProfile.tryParse({...json, 'severity': 11}), isNull);
    expect(IntakeCoachProfile.tryParse({...json, 'locale': 'de'}), isNull);
    expect(
      IntakeCoachProfile.tryParse({
        ...json,
        'situations': ['phone', 'not-a-situation', 'meetings'],
      })?.situations,
      [IntakeSituation.phone, IntakeSituation.meetings],
    );
  });

  test('model summaries with contact details or crisis text are refused', () {
    expect(
      acceptsModelSummary('Bu özet bir tanı değildir ve pratiği anlatır.'),
      isTrue,
    );
    expect(acceptsModelSummary('kısa'), isFalse);
    expect(
      acceptsModelSummary('Yaz bana deneme@example.com adresinden hemen.'),
      isFalse,
    );
    expect(
      acceptsModelSummary('Ara beni 05321112233 numaralı telefondan lütfen.'),
      isFalse,
    );
    expect(acceptsModelSummary('Kendimi öldürmek istiyorum bugün.'), isFalse);

    final clipped = cleanIntakeSummary('${'a' * 700}');
    expect(clipped.runes.length, 600);
    expect(clipped.endsWith('…'), isTrue);
  });

  test('syllable counts and speech rate', () {
    expect(turkishSyllables('saat'), 2);
    expect(turkishSyllables('öğretmen'), 3);
    expect(turkishSyllables('Anne elma aldı'), 6);
    expect(turkishSyllables('Işık'), 2);
    expect(englishSyllables('speech'), 1);
    expect(englishSyllables('people'), 2);
    expect(englishSyllables('create'), 2);
    expect(englishSyllables('the rhythm'), 2);
    expect(englishSyllables('beautiful'), 3);
    expect(syllablesForLocale('anne', locale: 'tr'), 2);
    expect(syllablesForLocale('speech', locale: 'en'), 1);
    expect(
      syllablesPerMinute(syllables: 120, duration: const Duration(seconds: 60)),
      120,
    );
    expect(
      syllablesPerMinute(syllables: 0, duration: const Duration(seconds: 30)),
      isNull,
    );
    expect(syllablesPerMinute(syllables: 10, duration: Duration.zero), isNull);
  });

  test('crisis detection matches the coach and ignores the idiom', () {
    expect(intakeTextHasRisk('Kendimi öldürmek istiyorum'), isTrue);
    expect(intakeTextHasRisk('I want to die'), isTrue);
    expect(intakeAnyRisk(['bugün', 'öldürücü bir sunum']), isFalse);
    expect(
      intakeAnyRisk(['sakinim', 'kendime zarar vermek istiyorum']),
      isTrue,
    );
  });
}
