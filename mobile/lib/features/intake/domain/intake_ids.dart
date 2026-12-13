/// Shared vocabulary for the intake profile. Names are the JSON contract
/// the coach reads; do not rename them.
enum IntakeSituation {
  phone,
  ownName,
  introductions,
  ordering,
  shopping,
  meetings,
  presentations,
  interviews,
  strangers,
  authority,
  family,
  friends,
  school,
  reading,
}

enum IntakeGoal {
  phone,
  work,
  social,
  ordering,
  presentations,
  interviews,
  reading,
  confidence,
  lessAvoidance,
  lessTension,
}

enum IntakeTechnique {
  easyOnset,
  lightContact,
  continuousVoicing,
  prolongedSpeech,
  pausing,
  rateControl,
  cancellation,
  pullOut,
  preparatorySet,
  voluntaryStuttering,
  desensitization,
  selfDisclosure,
  cognitiveRestructuring,
}

enum IntakeFlag {
  adultOnset,
  neurologicalEvent,
  medicationChange,
  clutteringSigns,
  highDistress,
  noCurrentSupport,
}

/// Low / moderate / high bands stored on the coach profile.
enum IntakeBand { low, moderate, high }

/// What the local summary recommends paying attention to first.
enum IntakePriority {
  referral,
  rate,
  restructuring,
  avoidance,
  feelings,
  support,
  foundations,
}

/// Weekly minute targets the rest of the app already offers.
const intakeWeeklyTargets = [30, 50, 70, 90, 105];

/// Coach profile may carry at most this many of each list.
const intakeMaxSituations = 5;
const intakeMaxGoals = 4;
const intakeMaxTechniques = 4;
const intakeMaxFlags = 4;
const intakeSummaryMaxChars = 600;

/// Levels the journey can grow into. Galaxies 7–8 are not shipped yet;
/// recommendations stay inside 1–30, but the contract allows 1–40.
const intakeMinLevel = 1;
const intakeMaxLevel = 40;

int intakeGalaxyForLevel(int level) {
  final clamped = level.clamp(intakeMinLevel, intakeMaxLevel);
  return ((clamped - 1) ~/ 5) + 1;
}

/// Where a recommended technique is first practised in the 30-level journey.
int intakeLevelForTechnique(IntakeTechnique technique) => switch (technique) {
  IntakeTechnique.easyOnset => 6,
  IntakeTechnique.lightContact => 8,
  IntakeTechnique.continuousVoicing => 9,
  IntakeTechnique.prolongedSpeech => 11,
  IntakeTechnique.pausing => 13,
  IntakeTechnique.rateControl => 12,
  IntakeTechnique.cancellation => 18,
  IntakeTechnique.pullOut => 19,
  IntakeTechnique.preparatorySet => 20,
  IntakeTechnique.voluntaryStuttering => 17,
  IntakeTechnique.desensitization => 21,
  IntakeTechnique.selfDisclosure => 23,
  IntakeTechnique.cognitiveRestructuring => 22,
};
