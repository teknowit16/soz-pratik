import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/features/auth/auth.dart';
import 'package:soz_pratik/features/profile/profile.dart';
import 'package:soz_pratik/features/progress/progress.dart';

void main() {
  test('steps run welcome, language, age, goal, privacy, target, intake', () {
    expect(OnboardingStep.values, [
      OnboardingStep.welcome,
      OnboardingStep.language,
      OnboardingStep.age,
      OnboardingStep.goal,
      OnboardingStep.privacy,
      OnboardingStep.target,
      OnboardingStep.portrait,
      OnboardingStep.intake,
    ]);
    const draft = OnboardingDraft();
    expect(draft.isFirstStep, isTrue);
    expect(draft.stepNumber, 1);
    expect(OnboardingDraft.stepCount, 8);
  });

  test('each step needs its answer before advancing', () {
    var draft = const OnboardingDraft().advance().advance();
    expect(draft.step, OnboardingStep.age);
    expect(draft.canContinue, isFalse);
    expect(draft.advance().step, OnboardingStep.age);

    draft = draft.withAgeGroup(AgeGroup.adult).advance();
    expect(draft.step, OnboardingStep.goal);
    expect(draft.advance().step, OnboardingStep.goal);

    draft = draft.withGoal(PracticeGoal.work).advance();
    expect(draft.step, OnboardingStep.privacy);
    expect(draft.canContinue, isFalse);
    expect(draft.advance().step, OnboardingStep.privacy);

    draft = draft.withLocalProfileConsent(true).advance();
    expect(draft.step, OnboardingStep.target);
    expect(draft.isLastStep, isFalse);
    expect(draft.canContinue, isTrue);
    draft = draft.advance();
    expect(draft.step, OnboardingStep.portrait);
    expect(draft.canContinue, isTrue);
    draft = draft.advance();
    expect(draft.step, OnboardingStep.intake);
    expect(draft.isLastStep, isTrue);
    expect(draft.canContinue, isTrue);
    expect(draft.advance().step, OnboardingStep.intake);
  });

  test('back goes one step and stops at the first step', () {
    final draft = const OnboardingDraft().advance().advance();
    expect(draft.back().step, OnboardingStep.language);
    expect(draft.back().back().back().step, OnboardingStep.welcome);
  });

  test('answers survive going back and forth', () {
    final draft = const OnboardingDraft(step: OnboardingStep.goal)
        .withAgeGroup(AgeGroup.adult)
        .withGoal(PracticeGoal.phone);
    final again = draft.back().advance();
    expect(again.ageGroup, AgeGroup.adult);
    expect(again.goal, PracticeGoal.phone);
  });

  test('optional voice permissions only apply to adults', () {
    var draft = const OnboardingDraft().withLocalAudio(true);
    expect(draft.allowLocalAudio, isFalse);
    draft = draft
        .withAgeGroup(AgeGroup.adult)
        .withLocalAudio(true)
        .withSpeechAnalysis(true);
    expect(draft.effectiveLocalAudio, isTrue);
    expect(draft.effectiveSpeechAnalysis, isTrue);

    draft = draft.withAgeGroup(AgeGroup.minor);
    expect(draft.allowLocalAudio, isTrue, reason: 'kept if they switch back');
    expect(draft.effectiveLocalAudio, isFalse);
    expect(draft.effectiveSpeechAnalysis, isFalse);
    expect(draft.withLocalAudio(false).allowLocalAudio, isTrue);
  });

  test('weekly target accepts only the offered options', () {
    const draft = OnboardingDraft();
    expect(draft.withWeeklyTarget(7).weeklyTarget, isNull);
    for (final minutes in PracticeProgress.targets) {
      expect(draft.withWeeklyTarget(minutes).weeklyTarget, minutes);
    }
  });

  test('draft is complete only with age, goal and consent', () {
    var draft = const OnboardingDraft();
    expect(draft.isComplete, isFalse);
    draft = draft.withAgeGroup(AgeGroup.minor);
    expect(draft.isComplete, isFalse);
    draft = draft.withGoal(PracticeGoal.daily);
    expect(draft.isComplete, isFalse);
    draft = draft.withLocalProfileConsent(true);
    expect(draft.isComplete, isTrue);
    expect(draft.withLocalProfileConsent(false).isComplete, isFalse);
  });
}
