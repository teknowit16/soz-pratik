import 'package:soz_pratik/core/l10n/l10n.dart';

import '../domain/intake_answers.dart';
import '../domain/intake_ids.dart';
import '../domain/intake_trend.dart';

String intakeModuleTitle(AppLocalizations l10n, IntakeModule module) =>
    switch (module) {
      IntakeModule.background => l10n.intakeModuleBackgroundTitle,
      IntakeModule.speech => l10n.intakeModuleSpeechTitle,
      IntakeModule.severity => l10n.intakeModuleSeverityTitle,
      IntakeModule.avoidance => l10n.intakeModuleAvoidanceTitle,
      IntakeModule.feelings => l10n.intakeModuleFeelingsTitle,
      IntakeModule.impact => l10n.intakeModuleImpactTitle,
      IntakeModule.sample => l10n.intakeModuleSampleTitle,
      IntakeModule.followup => l10n.intakeModuleFollowupTitle,
    };

String intakeModuleBody(AppLocalizations l10n, IntakeModule module) =>
    switch (module) {
      IntakeModule.background => l10n.intakeModuleBackgroundBody,
      IntakeModule.speech => l10n.intakeModuleSpeechBody,
      IntakeModule.severity => l10n.intakeModuleSeverityBody,
      IntakeModule.avoidance => l10n.intakeModuleAvoidanceBody,
      IntakeModule.feelings => l10n.intakeModuleFeelingsBody,
      IntakeModule.impact => l10n.intakeModuleImpactBody,
      IntakeModule.sample => l10n.intakeModuleSampleBody,
      IntakeModule.followup => l10n.intakeModuleFollowupBody,
    };

String intakeOnsetLabel(AppLocalizations l10n, OnsetAge value) =>
    switch (value) {
      OnsetAge.childhood => l10n.intakeOnsetChildhood,
      OnsetAge.adolescence => l10n.intakeOnsetAdolescence,
      OnsetAge.adulthood => l10n.intakeOnsetAdulthood,
      OnsetAge.unsure => l10n.intakeOnsetUnsure,
    };

String intakeFamilyLabel(AppLocalizations l10n, FamilyHistory value) =>
    switch (value) {
      FamilyHistory.yes => l10n.intakeFamilyYes,
      FamilyHistory.no => l10n.intakeFamilyNo,
      FamilyHistory.unsure => l10n.intakeFamilyUnsure,
    };

String intakeTherapyLabel(AppLocalizations l10n, TherapyHistory value) =>
    switch (value) {
      TherapyHistory.none => l10n.intakeTherapyNone,
      TherapyHistory.past => l10n.intakeTherapyPast,
      TherapyHistory.current => l10n.intakeTherapyCurrent,
    };

String intakeSupportLabel(AppLocalizations l10n, IntakeSupport value) =>
    switch (value) {
      IntakeSupport.none => l10n.intakeSupportNone,
      IntakeSupport.familyFriends => l10n.intakeSupportFamily,
      IntakeSupport.slp => l10n.intakeSupportSlp,
      IntakeSupport.selfHelp => l10n.intakeSupportSelfHelp,
      IntakeSupport.other => l10n.intakeSupportOther,
    };

String intakeRedFlagLabel(AppLocalizations l10n, IntakeRedFlag value) =>
    switch (value) {
      IntakeRedFlag.adultOnset => l10n.intakeRedFlagAdult,
      IntakeRedFlag.neurological => l10n.intakeRedFlagNeurological,
      IntakeRedFlag.medication => l10n.intakeRedFlagMedication,
      IntakeRedFlag.suddenChange => l10n.intakeRedFlagSudden,
    };

String intakeSpeechLabel(AppLocalizations l10n, SpeechItem value) =>
    switch (value) {
      SpeechItem.repetitions => l10n.intakeSpeechRepetitions,
      SpeechItem.prolongations => l10n.intakeSpeechProlongations,
      SpeechItem.blocks => l10n.intakeSpeechBlocks,
      SpeechItem.tension => l10n.intakeSpeechTension,
      SpeechItem.secondary => l10n.intakeSpeechSecondary,
    };

String intakeClutterLabel(AppLocalizations l10n, ClutterItem value) =>
    switch (value) {
      ClutterItem.rate => l10n.intakeClutterRate,
      ClutterItem.collapsing => l10n.intakeClutterCollapsing,
      ClutterItem.understanding => l10n.intakeClutterUnderstanding,
      ClutterItem.awareness => l10n.intakeClutterAwareness,
    };

String intakeFrequencyLabel(AppLocalizations l10n, int value) =>
    switch (value) {
      0 => l10n.intakeFrequency0,
      1 => l10n.intakeFrequency1,
      2 => l10n.intakeFrequency2,
      _ => l10n.intakeFrequency3,
    };

String intakeSituationLabel(AppLocalizations l10n, IntakeSituation value) =>
    switch (value) {
      IntakeSituation.phone => l10n.intakeSituationPhone,
      IntakeSituation.ownName => l10n.intakeSituationOwnName,
      IntakeSituation.introductions => l10n.intakeSituationIntroductions,
      IntakeSituation.ordering => l10n.intakeSituationOrdering,
      IntakeSituation.shopping => l10n.intakeSituationShopping,
      IntakeSituation.meetings => l10n.intakeSituationMeetings,
      IntakeSituation.presentations => l10n.intakeSituationPresentations,
      IntakeSituation.interviews => l10n.intakeSituationInterviews,
      IntakeSituation.strangers => l10n.intakeSituationStrangers,
      IntakeSituation.authority => l10n.intakeSituationAuthority,
      IntakeSituation.family => l10n.intakeSituationFamily,
      IntakeSituation.friends => l10n.intakeSituationFriends,
      IntakeSituation.school => l10n.intakeSituationSchool,
      IntakeSituation.reading => l10n.intakeSituationReading,
    };

String intakeAvoidanceLabel(AppLocalizations l10n, AvoidanceItem value) =>
    switch (value) {
      AvoidanceItem.substitution => l10n.intakeAvoidanceSubstitution,
      AvoidanceItem.circumlocution => l10n.intakeAvoidanceCircumlocution,
      AvoidanceItem.situations => l10n.intakeAvoidanceSituations,
      AvoidanceItem.pretending => l10n.intakeAvoidancePretending,
      AvoidanceItem.lettingOthers => l10n.intakeAvoidanceLettingOthers,
    };

String intakeFeelingLabel(AppLocalizations l10n, FeelingItem value) =>
    switch (value) {
      FeelingItem.anxiety => l10n.intakeFeelingAnxiety,
      FeelingItem.negativeEvaluation => l10n.intakeFeelingEvaluation,
      FeelingItem.shame => l10n.intakeFeelingShame,
      FeelingItem.selfEfficacy => l10n.intakeFeelingEfficacy,
    };

String intakeIntensityLabel(AppLocalizations l10n, int value) =>
    switch (value) {
      0 => l10n.intakeIntensity0,
      1 => l10n.intakeIntensity1,
      2 => l10n.intakeIntensity2,
      _ => l10n.intakeIntensity3,
    };

String intakeDaysLabel(AppLocalizations l10n, int value) => switch (value) {
  0 => l10n.intakeDays0,
  1 => l10n.intakeDays1,
  2 => l10n.intakeDays2,
  _ => l10n.intakeDays3,
};

String intakeImpactLabel(AppLocalizations l10n, ImpactArea value) =>
    switch (value) {
      ImpactArea.work => l10n.intakeImpactWork,
      ImpactArea.school => l10n.intakeImpactSchool,
      ImpactArea.social => l10n.intakeImpactSocial,
      ImpactArea.relationship => l10n.intakeImpactRelationship,
    };

String intakeGoalLabel(AppLocalizations l10n, IntakeGoal value) =>
    switch (value) {
      IntakeGoal.phone => l10n.intakeGoalPhone,
      IntakeGoal.work => l10n.intakeGoalWork,
      IntakeGoal.social => l10n.intakeGoalSocial,
      IntakeGoal.ordering => l10n.intakeGoalOrdering,
      IntakeGoal.presentations => l10n.intakeGoalPresentations,
      IntakeGoal.interviews => l10n.intakeGoalInterviews,
      IntakeGoal.reading => l10n.intakeGoalReading,
      IntakeGoal.confidence => l10n.intakeGoalConfidence,
      IntakeGoal.lessAvoidance => l10n.intakeGoalLessAvoidance,
      IntakeGoal.lessTension => l10n.intakeGoalLessTension,
    };

String intakeReadinessLabel(AppLocalizations l10n, IntakeReadiness value) =>
    switch (value) {
      IntakeReadiness.precontemplation => l10n.intakeReadinessPre,
      IntakeReadiness.contemplation => l10n.intakeReadinessContemplation,
      IntakeReadiness.preparation => l10n.intakeReadinessPreparation,
      IntakeReadiness.action => l10n.intakeReadinessAction,
      IntakeReadiness.maintenance => l10n.intakeReadinessMaintenance,
    };

String intakeTimeLabel(AppLocalizations l10n, PracticeTimePref value) =>
    switch (value) {
      PracticeTimePref.morning => l10n.intakeTimeMorning,
      PracticeTimePref.afternoon => l10n.intakeTimeAfternoon,
      PracticeTimePref.evening => l10n.intakeTimeEvening,
      PracticeTimePref.flexible => l10n.intakeTimeFlexible,
    };

String intakeBandLabel(AppLocalizations l10n, IntakeBand? band) =>
    switch (band) {
      IntakeBand.low => l10n.intakeBandLow,
      IntakeBand.moderate => l10n.intakeBandModerate,
      IntakeBand.high => l10n.intakeBandHigh,
      null => l10n.intakeBandUnknown,
    };

String intakePriorityLabel(AppLocalizations l10n, IntakePriority value) =>
    switch (value) {
      IntakePriority.referral => l10n.intakePriorityReferral,
      IntakePriority.rate => l10n.intakePriorityRate,
      IntakePriority.restructuring => l10n.intakePriorityRestructuring,
      IntakePriority.avoidance => l10n.intakePriorityAvoidance,
      IntakePriority.feelings => l10n.intakePriorityFeelings,
      IntakePriority.support => l10n.intakePrioritySupport,
      IntakePriority.foundations => l10n.intakePriorityFoundations,
    };

String intakeTechniqueLabel(AppLocalizations l10n, IntakeTechnique value) =>
    switch (value) {
      IntakeTechnique.easyOnset => l10n.intakeTechniqueEasyOnset,
      IntakeTechnique.lightContact => l10n.intakeTechniqueLightContact,
      IntakeTechnique.continuousVoicing =>
        l10n.intakeTechniqueContinuousVoicing,
      IntakeTechnique.prolongedSpeech => l10n.intakeTechniqueProlongedSpeech,
      IntakeTechnique.pausing => l10n.intakeTechniquePausing,
      IntakeTechnique.rateControl => l10n.intakeTechniqueRateControl,
      IntakeTechnique.cancellation => l10n.intakeTechniqueCancellation,
      IntakeTechnique.pullOut => l10n.intakeTechniquePullOut,
      IntakeTechnique.preparatorySet => l10n.intakeTechniquePreparatorySet,
      IntakeTechnique.voluntaryStuttering =>
        l10n.intakeTechniqueVoluntaryStuttering,
      IntakeTechnique.desensitization => l10n.intakeTechniqueDesensitization,
      IntakeTechnique.selfDisclosure => l10n.intakeTechniqueSelfDisclosure,
      IntakeTechnique.cognitiveRestructuring =>
        l10n.intakeTechniqueCognitiveRestructuring,
    };

String intakeFlagLabel(AppLocalizations l10n, IntakeFlag value) =>
    switch (value) {
      IntakeFlag.adultOnset => l10n.intakeFlagAdultOnset,
      IntakeFlag.neurologicalEvent => l10n.intakeFlagNeurological,
      IntakeFlag.medicationChange => l10n.intakeFlagMedication,
      IntakeFlag.clutteringSigns => l10n.intakeFlagCluttering,
      IntakeFlag.highDistress => l10n.intakeFlagDistress,
      IntakeFlag.noCurrentSupport => l10n.intakeFlagSupport,
    };

String intakeTrendLabel(AppLocalizations l10n, IntakeTrend trend) =>
    switch (trend) {
      IntakeTrend.empty => l10n.intakeProgressEmpty,
      IntakeTrend.unrated => l10n.intakeTrendUnrated,
      IntakeTrend.first => l10n.intakeTrendFirst,
      IntakeTrend.easier => l10n.intakeTrendEasier,
      IntakeTrend.same => l10n.intakeTrendSame,
      IntakeTrend.harder => l10n.intakeTrendHarder,
    };
