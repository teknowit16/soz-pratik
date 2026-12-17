import 'package:flutter/foundation.dart';
import 'package:soz_pratik/features/profile/domain/user_model.dart';
import 'package:soz_pratik/features/progress/domain/practice_progress.dart';

/// First-run steps in display order.
enum OnboardingStep {
  welcome,
  language,
  age,
  goal,
  privacy,
  target,
  portrait,
  intake,
}

/// Unsaved first-run choices. Every transition returns a new draft, so the
/// flow can be unit tested without widgets or storage.
@immutable
final class OnboardingDraft {
  const OnboardingDraft({
    this.step = OnboardingStep.welcome,
    this.ageGroup,
    this.goal,
    this.acceptLocalProfile = false,
    this.allowLocalAudio = false,
    this.allowSpeechAnalysis = false,
    this.weeklyTarget,
    this.displayName,
    this.ageYears,
    this.portraitPng,
  });

  final OnboardingStep step;
  final AgeGroup? ageGroup;
  final PracticeGoal? goal;
  final bool acceptLocalProfile;

  /// Optional consents as toggled. Only adults can use them, so the saved
  /// values go through [effectiveLocalAudio] and [effectiveSpeechAnalysis].
  final bool allowLocalAudio;
  final bool allowSpeechAnalysis;

  /// Weekly minutes picked in this flow; `null` keeps the stored target.
  final int? weeklyTarget;

  /// Optional name, age and photo. Skipping the portrait step clears them.
  final String? displayName;
  final int? ageYears;
  final Uint8List? portraitPng;

  bool get isAdult => ageGroup == AgeGroup.adult;
  bool get effectiveLocalAudio => isAdult && allowLocalAudio;
  bool get effectiveSpeechAnalysis => isAdult && allowSpeechAnalysis;

  bool get isFirstStep => step == OnboardingStep.values.first;
  bool get isLastStep => step == OnboardingStep.values.last;

  /// 1-based position for "step x of y" labels.
  int get stepNumber => step.index + 1;
  static int get stepCount => OnboardingStep.values.length;

  /// Whether the current step has what it needs to move on.
  bool get canContinue => switch (step) {
    OnboardingStep.welcome || OnboardingStep.language => true,
    OnboardingStep.age => ageGroup != null,
    OnboardingStep.goal => goal != null,
    OnboardingStep.privacy => acceptLocalProfile,
    OnboardingStep.target => isComplete,
    OnboardingStep.portrait => _portraitReady,
    OnboardingStep.intake => isComplete,
  };

  /// Everything required to save the profile has been chosen.
  bool get isComplete =>
      ageGroup != null &&
      goal != null &&
      acceptLocalProfile &&
      (weeklyTarget == null || PracticeProgress.targets.contains(weeklyTarget));

  bool get _portraitReady {
    final name = displayName?.trim() ?? '';
    if (name.runes.length > 50) return false;
    final age = ageYears;
    if (age != null && (age < minProfileAge || age > maxProfileAge)) {
      return false;
    }
    return true;
  }

  /// Moves to the next step when the current one is ready.
  OnboardingDraft advance() => !canContinue || isLastStep
      ? this
      : _copyWith(step: OnboardingStep.values[step.index + 1]);

  /// Moves one step back; unchanged on the first step.
  OnboardingDraft back() => isFirstStep
      ? this
      : _copyWith(step: OnboardingStep.values[step.index - 1]);

  OnboardingDraft withAgeGroup(AgeGroup ageGroup) =>
      _copyWith(ageGroup: ageGroup);

  OnboardingDraft withGoal(PracticeGoal goal) => _copyWith(goal: goal);

  OnboardingDraft withLocalProfileConsent(bool accepted) =>
      _copyWith(acceptLocalProfile: accepted);

  /// Ignored unless the draft is for an adult.
  OnboardingDraft withLocalAudio(bool allowed) =>
      isAdult ? _copyWith(allowLocalAudio: allowed) : this;

  /// Ignored unless the draft is for an adult.
  OnboardingDraft withSpeechAnalysis(bool allowed) =>
      isAdult ? _copyWith(allowSpeechAnalysis: allowed) : this;

  /// Ignored for values outside [PracticeProgress.targets].
  OnboardingDraft withWeeklyTarget(int minutes) =>
      PracticeProgress.targets.contains(minutes)
      ? _copyWith(weeklyTarget: minutes)
      : this;

  /// Clears the optional answers and leaves the portrait step.
  OnboardingDraft skipPortrait() => _copyWith(
    step: isLastStep ? step : OnboardingStep.values[step.index + 1],
    clearName: true,
    clearAge: true,
    clearPortrait: true,
  );

  OnboardingDraft withPortrait({
    String? displayName,
    bool clearName = false,
    int? ageYears,
    bool clearAge = false,
    Uint8List? portraitPng,
    bool clearPortrait = false,
  }) => _copyWith(
    displayName: displayName,
    clearName: clearName,
    ageYears: ageYears,
    clearAge: clearAge,
    portraitPng: portraitPng,
    clearPortrait: clearPortrait,
  );

  OnboardingDraft _copyWith({
    OnboardingStep? step,
    AgeGroup? ageGroup,
    PracticeGoal? goal,
    bool? acceptLocalProfile,
    bool? allowLocalAudio,
    bool? allowSpeechAnalysis,
    int? weeklyTarget,
    String? displayName,
    bool clearName = false,
    int? ageYears,
    bool clearAge = false,
    Uint8List? portraitPng,
    bool clearPortrait = false,
  }) => OnboardingDraft(
    step: step ?? this.step,
    ageGroup: ageGroup ?? this.ageGroup,
    goal: goal ?? this.goal,
    acceptLocalProfile: acceptLocalProfile ?? this.acceptLocalProfile,
    allowLocalAudio: allowLocalAudio ?? this.allowLocalAudio,
    allowSpeechAnalysis: allowSpeechAnalysis ?? this.allowSpeechAnalysis,
    weeklyTarget: weeklyTarget ?? this.weeklyTarget,
    displayName: clearName ? null : displayName ?? this.displayName,
    ageYears: clearAge ? null : ageYears ?? this.ageYears,
    portraitPng: clearPortrait ? null : portraitPng ?? this.portraitPng,
  );
}
