import 'intake_ids.dart';

enum IntakeModule {
  background,
  speech,
  severity,
  avoidance,
  feelings,
  impact,
  sample,
  followup,
}

enum OnsetAge { childhood, adolescence, adulthood, unsure }

enum FamilyHistory { yes, no, unsure }

enum TherapyHistory { none, past, current }

enum IntakeSupport { none, familyFriends, slp, selfHelp, other }

enum IntakeRedFlag { adultOnset, neurological, medication, suddenChange }

enum SpeechItem { repetitions, prolongations, blocks, tension, secondary }

enum ClutterItem { rate, collapsing, understanding, awareness }

enum AvoidanceItem {
  substitution,
  circumlocution,
  situations,
  pretending,
  lettingOthers,
}

enum FeelingItem { anxiety, negativeEvaluation, shame, selfEfficacy }

enum ImpactArea { work, school, social, relationship }

enum IntakeReadiness {
  precontemplation,
  contemplation,
  preparation,
  action,
  maintenance,
}

enum PracticeTimePref { morning, afternoon, evening, flexible }

const intakeNoteMaxChars = 600;
const intakeFollowupMax = 3;
const intakeLanguages = ['tr', 'en', 'other'];

/// Take ids for the optional speech sample. Valid for [TakeStore].
const intakeReadingTakeId = 'intake-reading';
const intakeSpontaneousTakeId = 'intake-spontaneous';

const _unset = Object();

/// One person's answers. Unanswered is null or absent, never a guessed zero.
final class IntakeAnswers {
  const IntakeAnswers({
    this.onset,
    this.family,
    this.therapy,
    this.currentSlp,
    this.languages = const {},
    this.support,
    this.redFlags = const {},
    this.speech = const {},
    this.clutter = const {},
    this.severityTypical,
    this.severityBest,
    this.severityWorst,
    this.situations = const {},
    this.avoidance = const {},
    this.feelings = const {},
    this.phqInterest,
    this.phqMood,
    this.gadNervous,
    this.gadControl,
    this.feelingsNote = '',
    this.impact = const {},
    this.goals = const {},
    this.readiness,
    this.practiceTime,
    this.sampleRating,
    this.readingTranscript = '',
    this.spontaneousTranscript = '',
    this.readingRate,
    this.spontaneousRate,
    this.followupQuestions = const [],
    this.followupAnswers = const [],
  });

  final OnsetAge? onset;
  final FamilyHistory? family;
  final TherapyHistory? therapy;
  final bool? currentSlp;
  final Set<String> languages;
  final IntakeSupport? support;
  final Set<IntakeRedFlag> redFlags;
  final Map<SpeechItem, int> speech;
  final Map<ClutterItem, int> clutter;
  final int? severityTypical;
  final int? severityBest;
  final int? severityWorst;
  final Map<IntakeSituation, int> situations;
  final Map<AvoidanceItem, int> avoidance;
  final Map<FeelingItem, int> feelings;
  final int? phqInterest;
  final int? phqMood;
  final int? gadNervous;
  final int? gadControl;
  final String feelingsNote;
  final Map<ImpactArea, int> impact;
  final Set<IntakeGoal> goals;
  final IntakeReadiness? readiness;
  final PracticeTimePref? practiceTime;
  final int? sampleRating;
  final String readingTranscript;
  final String spontaneousTranscript;
  final double? readingRate;
  final double? spontaneousRate;
  final List<String> followupQuestions;
  final List<String> followupAnswers;

  /// Free text that can carry a crisis statement, including transcripts.
  Iterable<String> get riskTexts => [
    feelingsNote,
    readingTranscript,
    spontaneousTranscript,
    ...followupAnswers,
  ];

  IntakeAnswers cleared(IntakeModule module) => switch (module) {
    IntakeModule.background => copyWith(
      onset: null,
      family: null,
      therapy: null,
      currentSlp: null,
      languages: const {},
      support: null,
      redFlags: const {},
    ),
    IntakeModule.speech => copyWith(speech: const {}, clutter: const {}),
    IntakeModule.severity => copyWith(
      severityTypical: null,
      severityBest: null,
      severityWorst: null,
      situations: const {},
    ),
    IntakeModule.avoidance => copyWith(avoidance: const {}),
    IntakeModule.feelings => copyWith(
      feelings: const {},
      phqInterest: null,
      phqMood: null,
      gadNervous: null,
      gadControl: null,
      feelingsNote: '',
    ),
    IntakeModule.impact => copyWith(
      impact: const {},
      goals: const {},
      readiness: null,
      practiceTime: null,
    ),
    IntakeModule.sample => copyWith(
      sampleRating: null,
      readingTranscript: '',
      spontaneousTranscript: '',
      readingRate: null,
      spontaneousRate: null,
    ),
    IntakeModule.followup => copyWith(
      followupQuestions: const [],
      followupAnswers: const [],
    ),
  };

  IntakeAnswers copyWith({
    Object? onset = _unset,
    Object? family = _unset,
    Object? therapy = _unset,
    Object? currentSlp = _unset,
    Set<String>? languages,
    Object? support = _unset,
    Set<IntakeRedFlag>? redFlags,
    Map<SpeechItem, int>? speech,
    Map<ClutterItem, int>? clutter,
    Object? severityTypical = _unset,
    Object? severityBest = _unset,
    Object? severityWorst = _unset,
    Map<IntakeSituation, int>? situations,
    Map<AvoidanceItem, int>? avoidance,
    Map<FeelingItem, int>? feelings,
    Object? phqInterest = _unset,
    Object? phqMood = _unset,
    Object? gadNervous = _unset,
    Object? gadControl = _unset,
    String? feelingsNote,
    Map<ImpactArea, int>? impact,
    Set<IntakeGoal>? goals,
    Object? readiness = _unset,
    Object? practiceTime = _unset,
    Object? sampleRating = _unset,
    String? readingTranscript,
    String? spontaneousTranscript,
    Object? readingRate = _unset,
    Object? spontaneousRate = _unset,
    List<String>? followupQuestions,
    List<String>? followupAnswers,
  }) => IntakeAnswers(
    onset: onset == _unset ? this.onset : onset as OnsetAge?,
    family: family == _unset ? this.family : family as FamilyHistory?,
    therapy: therapy == _unset ? this.therapy : therapy as TherapyHistory?,
    currentSlp: currentSlp == _unset ? this.currentSlp : currentSlp as bool?,
    languages: languages ?? this.languages,
    support: support == _unset ? this.support : support as IntakeSupport?,
    redFlags: redFlags ?? this.redFlags,
    speech: speech ?? this.speech,
    clutter: clutter ?? this.clutter,
    severityTypical: severityTypical == _unset
        ? this.severityTypical
        : severityTypical as int?,
    severityBest: severityBest == _unset
        ? this.severityBest
        : severityBest as int?,
    severityWorst: severityWorst == _unset
        ? this.severityWorst
        : severityWorst as int?,
    situations: situations ?? this.situations,
    avoidance: avoidance ?? this.avoidance,
    feelings: feelings ?? this.feelings,
    phqInterest: phqInterest == _unset ? this.phqInterest : phqInterest as int?,
    phqMood: phqMood == _unset ? this.phqMood : phqMood as int?,
    gadNervous: gadNervous == _unset ? this.gadNervous : gadNervous as int?,
    gadControl: gadControl == _unset ? this.gadControl : gadControl as int?,
    feelingsNote: feelingsNote ?? this.feelingsNote,
    impact: impact ?? this.impact,
    goals: goals ?? this.goals,
    readiness: readiness == _unset
        ? this.readiness
        : readiness as IntakeReadiness?,
    practiceTime: practiceTime == _unset
        ? this.practiceTime
        : practiceTime as PracticeTimePref?,
    sampleRating: sampleRating == _unset
        ? this.sampleRating
        : sampleRating as int?,
    readingTranscript: readingTranscript ?? this.readingTranscript,
    spontaneousTranscript: spontaneousTranscript ?? this.spontaneousTranscript,
    readingRate: readingRate == _unset
        ? this.readingRate
        : readingRate as double?,
    spontaneousRate: spontaneousRate == _unset
        ? this.spontaneousRate
        : spontaneousRate as double?,
    followupQuestions: followupQuestions ?? this.followupQuestions,
    followupAnswers: followupAnswers ?? this.followupAnswers,
  );

  Map<String, Object?> toJson() => {
    'onset': onset?.name,
    'family': family?.name,
    'therapy': therapy?.name,
    'currentSlp': currentSlp,
    'languages': languages.toList()..sort(),
    'support': support?.name,
    'redFlags': redFlags.map((flag) => flag.name).toList()..sort(),
    'speech': _named(speech),
    'clutter': _named(clutter),
    'severityTypical': severityTypical,
    'severityBest': severityBest,
    'severityWorst': severityWorst,
    'situations': _named(situations),
    'avoidance': _named(avoidance),
    'feelings': _named(feelings),
    'phqInterest': phqInterest,
    'phqMood': phqMood,
    'gadNervous': gadNervous,
    'gadControl': gadControl,
    'feelingsNote': feelingsNote,
    'impact': _named(impact),
    'goals': goals.map((goal) => goal.name).toList()..sort(),
    'readiness': readiness?.name,
    'practiceTime': practiceTime?.name,
    'sampleRating': sampleRating,
    'readingTranscript': readingTranscript,
    'spontaneousTranscript': spontaneousTranscript,
    'readingRate': readingRate,
    'spontaneousRate': spontaneousRate,
    'followupQuestions': followupQuestions,
    'followupAnswers': followupAnswers,
  };

  static IntakeAnswers fromJson(Object? json) {
    if (json is! Map) return const IntakeAnswers();
    final map = json.cast<Object?, Object?>();
    return IntakeAnswers(
      onset: _enum(OnsetAge.values, map['onset']),
      family: _enum(FamilyHistory.values, map['family']),
      therapy: _enum(TherapyHistory.values, map['therapy']),
      currentSlp: map['currentSlp'] is bool ? map['currentSlp'] as bool : null,
      languages: {
        for (final item in _stringList(map['languages']))
          if (intakeLanguages.contains(item)) item,
      },
      support: _enum(IntakeSupport.values, map['support']),
      redFlags: {
        for (final item in _stringList(map['redFlags']))
          if (_enum(IntakeRedFlag.values, item) case final flag?) flag,
      },
      speech: _scoreMap(SpeechItem.values, map['speech'], 3),
      clutter: _scoreMap(ClutterItem.values, map['clutter'], 3),
      severityTypical: _score(map['severityTypical'], 8),
      severityBest: _score(map['severityBest'], 8),
      severityWorst: _score(map['severityWorst'], 8),
      situations: _scoreMap(IntakeSituation.values, map['situations'], 8),
      avoidance: _scoreMap(AvoidanceItem.values, map['avoidance'], 3),
      feelings: _scoreMap(FeelingItem.values, map['feelings'], 3),
      phqInterest: _score(map['phqInterest'], 3),
      phqMood: _score(map['phqMood'], 3),
      gadNervous: _score(map['gadNervous'], 3),
      gadControl: _score(map['gadControl'], 3),
      feelingsNote: _note(map['feelingsNote']),
      impact: _scoreMap(ImpactArea.values, map['impact'], 3),
      goals: {
        for (final item in _stringList(map['goals']))
          if (_enum(IntakeGoal.values, item) case final goal?) goal,
      },
      readiness: _enum(IntakeReadiness.values, map['readiness']),
      practiceTime: _enum(PracticeTimePref.values, map['practiceTime']),
      sampleRating: _score(map['sampleRating'], 8),
      readingTranscript: _note(map['readingTranscript']),
      spontaneousTranscript: _note(map['spontaneousTranscript']),
      readingRate: _rate(map['readingRate']),
      spontaneousRate: _rate(map['spontaneousRate']),
      followupQuestions: _notes(map['followupQuestions'], 300),
      followupAnswers: _notes(map['followupAnswers'], intakeNoteMaxChars),
    );
  }
}

Map<String, int> _named(Map<Enum, int> values) => {
  for (final entry in values.entries) entry.key.name: entry.value,
};

T? _enum<T extends Enum>(List<T> values, Object? raw) {
  if (raw is! String) return null;
  for (final value in values) {
    if (value.name == raw) return value;
  }
  return null;
}

int? _score(Object? raw, int max) {
  if (raw is! num) return null;
  final value = raw.toInt();
  if (value < 0 || value > max) return null;
  return value;
}

Map<T, int> _scoreMap<T extends Enum>(List<T> values, Object? raw, int max) {
  if (raw is! Map) return const {};
  final parsed = <T, int>{};
  for (final entry in raw.entries) {
    final key = _enum(values, entry.key);
    final score = _score(entry.value, max);
    if (key != null && score != null) parsed[key] = score;
  }
  return parsed;
}

List<String> _stringList(Object? raw) => raw is List
    ? [
        for (final item in raw)
          if (item is String) item,
      ]
    : const [];

String _note(Object? raw) {
  if (raw is! String) return '';
  return _clip(_clean(raw), intakeNoteMaxChars);
}

List<String> _notes(Object? raw, int maxChars) {
  if (raw is! List) return const [];
  final notes = <String>[];
  for (final item in raw) {
    if (item is! String) continue;
    final note = _clip(_clean(item), maxChars);
    if (note.isEmpty) continue;
    notes.add(note);
    if (notes.length == intakeFollowupMax) break;
  }
  return notes;
}

double? _rate(Object? raw) {
  if (raw is! num) return null;
  final value = raw.toDouble();
  if (!value.isFinite || value <= 0 || value > 600) return null;
  return (value * 10).round() / 10;
}

String _clean(String raw) => raw
    .replaceAll(RegExp(r'[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]'), ' ')
    .replaceAll(RegExp(r'[ \t]+'), ' ')
    .trim();

String _clip(String text, int maxChars) {
  final chars = text.runes.toList();
  if (chars.length <= maxChars) return text;
  return String.fromCharCodes(chars.take(maxChars));
}
