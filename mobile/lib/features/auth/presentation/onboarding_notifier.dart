import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/features/profile/profile.dart';

enum OnboardingStep { age, goal, privacy }

final onboardingDraftProvider =
    NotifierProvider.autoDispose<OnboardingNotifier, OnboardingDraft>(
      OnboardingNotifier.new,
    );

final class OnboardingDraft {
  const OnboardingDraft({
    this.step = OnboardingStep.age,
    this.ageGroup,
    this.goal,
    this.acceptLocalProfile = false,
    this.allowLocalAudio = false,
    this.allowSpeechAnalysis = false,
  });

  final OnboardingStep step;
  final AgeGroup? ageGroup;
  final PracticeGoal? goal;
  final bool acceptLocalProfile;
  final bool allowLocalAudio;
  final bool allowSpeechAnalysis;

  bool get canContinue => switch (step) {
    OnboardingStep.age => ageGroup != null,
    OnboardingStep.goal => goal != null,
    OnboardingStep.privacy =>
      ageGroup != null && goal != null && acceptLocalProfile,
  };

  OnboardingDraft _copyWith({
    OnboardingStep? step,
    AgeGroup? ageGroup,
    PracticeGoal? goal,
    bool? acceptLocalProfile,
    bool? allowLocalAudio,
    bool? allowSpeechAnalysis,
  }) => OnboardingDraft(
    step: step ?? this.step,
    ageGroup: ageGroup ?? this.ageGroup,
    goal: goal ?? this.goal,
    acceptLocalProfile: acceptLocalProfile ?? this.acceptLocalProfile,
    allowLocalAudio: allowLocalAudio ?? this.allowLocalAudio,
    allowSpeechAnalysis: allowSpeechAnalysis ?? this.allowSpeechAnalysis,
  );
}

/// Edits are temporary until the final confirmation; leaving discards them.
final class OnboardingNotifier extends Notifier<OnboardingDraft> {
  @override
  OnboardingDraft build() {
    final user = ref.read(profileStateProvider).asData?.value;
    return OnboardingDraft(
      ageGroup: user?.ageGroup,
      goal: user?.goal,
      acceptLocalProfile: user?.onboardingCompleted ?? false,
      allowLocalAudio: user?.localAudioAllowed ?? false,
      allowSpeechAnalysis: user?.speechAnalysisAllowed ?? false,
    );
  }

  void selectAge(AgeGroup? ageGroup) {
    if (ageGroup != null) state = state._copyWith(ageGroup: ageGroup);
  }

  void selectGoal(PracticeGoal? goal) {
    if (goal != null) state = state._copyWith(goal: goal);
  }

  void setProfileConsent(bool? accepted) =>
      state = state._copyWith(acceptLocalProfile: accepted ?? false);

  void setLocalAudio(bool allowed) {
    if (state.ageGroup == AgeGroup.adult) {
      state = state._copyWith(allowLocalAudio: allowed);
    }
  }

  void setSpeechAnalysis(bool allowed) {
    if (state.ageGroup == AgeGroup.adult) {
      state = state._copyWith(allowSpeechAnalysis: allowed);
    }
  }

  void back() {
    if (state.step == OnboardingStep.age) return;
    state = state._copyWith(step: OnboardingStep.values[state.step.index - 1]);
  }

  void advance() {
    if (!state.canContinue || state.step == OnboardingStep.privacy) return;
    state = state._copyWith(step: OnboardingStep.values[state.step.index + 1]);
  }

  Future<void> save() async {
    final draft = state;
    if (draft.step != OnboardingStep.privacy || !draft.canContinue) {
      throw StateError('Kurulum tercihleri tamamlanmadı.');
    }
    await ref
        .read(profileStateProvider.notifier)
        .completeOnboarding(
          ageGroup: draft.ageGroup!,
          goal: draft.goal!,
          acceptLocalProfile: draft.acceptLocalProfile,
          allowLocalAudio: draft.allowLocalAudio,
          allowSpeechAnalysis: draft.allowSpeechAnalysis,
        );
  }
}
