import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/features/profile/profile.dart';
import 'package:soz_pratik/features/progress/progress.dart';

import '../domain/onboarding_draft.dart';

final onboardingDraftProvider =
    NotifierProvider.autoDispose<OnboardingNotifier, OnboardingDraft>(
      OnboardingNotifier.new,
    );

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
    if (ageGroup != null) state = state.withAgeGroup(ageGroup);
  }

  void selectGoal(PracticeGoal? goal) {
    if (goal != null) state = state.withGoal(goal);
  }

  void setProfileConsent(bool? accepted) =>
      state = state.withLocalProfileConsent(accepted ?? false);

  void setLocalAudio(bool allowed) => state = state.withLocalAudio(allowed);

  void setSpeechAnalysis(bool allowed) =>
      state = state.withSpeechAnalysis(allowed);

  void selectWeeklyTarget(int minutes) =>
      state = state.withWeeklyTarget(minutes);

  void back() => state = state.back();

  void advance() => state = state.advance();

  /// Saves the weekly target first: it is safe to repeat, so a failed
  /// profile write can simply be retried without a half-finished setup.
  Future<void> save() async {
    final draft = state;
    if (!draft.isLastStep || !draft.isComplete) {
      throw StateError('Onboarding is not complete.');
    }
    final target = draft.weeklyTarget;
    final stored = ref.read(progressProvider).asData?.value.weeklyTarget;
    if (target != null && target != stored) {
      await ref.read(progressProvider.notifier).setWeeklyTarget(target);
    }
    await ref
        .read(profileStateProvider.notifier)
        .completeOnboarding(
          ageGroup: draft.ageGroup!,
          goal: draft.goal!,
          acceptLocalProfile: draft.acceptLocalProfile,
          allowLocalAudio: draft.effectiveLocalAudio,
          allowSpeechAnalysis: draft.effectiveSpeechAnalysis,
        );
  }
}
