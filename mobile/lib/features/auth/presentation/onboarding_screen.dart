import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/intake/application/intake_launch.dart';
import 'package:soz_pratik/features/profile/presentation/birth_date_field.dart';
import 'package:soz_pratik/features/profile/presentation/portrait_avatar.dart';
import 'package:soz_pratik/features/profile/profile.dart';
import 'package:soz_pratik/features/progress/progress.dart';

import '../domain/onboarding_draft.dart';
import 'onboarding_illustration.dart';
import 'onboarding_notifier.dart';
import 'onboarding_widgets.dart';

/// Multi-step first-run flow. Also used from Settings to redo the setup, in
/// which case [onDone] closes the page. Nothing is stored until the last step
/// is confirmed.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});

  /// Called after the preferences were saved.
  final VoidCallback onDone;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  bool _saving = false;
  bool _saveFailed = false;

  OnboardingNotifier get _notifier =>
      ref.read(onboardingDraftProvider.notifier);

  void _back() {
    if (_saving) return;
    final draft = ref.read(onboardingDraftProvider);
    if (draft.isFirstStep) {
      Navigator.of(context).maybePop();
      return;
    }
    _notifier.back();
    if (_saveFailed) setState(() => _saveFailed = false);
  }

  Future<void> _continue() => _save(openIntake: false);

  Future<void> _startIntake() => _save(openIntake: true);

  Future<void> _save({required bool openIntake}) async {
    final draft = ref.read(onboardingDraftProvider);
    if (!draft.canContinue || _saving) return;
    if (!draft.isLastStep) {
      _notifier.advance();
      return;
    }
    if (openIntake) {
      ref.read(intakeLaunchPendingProvider.notifier).request();
    } else {
      ref.read(intakeLaunchPendingProvider.notifier).consume();
    }
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await _notifier.save();
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _saveFailed = true;
        });
      }
      return;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final draft = ref.watch(onboardingDraftProvider);
    final editing =
        ref.watch(profileStateProvider).asData?.value.onboardingCompleted ??
        false;
    final canGoBack = !draft.isFirstStep || Navigator.of(context).canPop();
    return PopScope(
      canPop: draft.isFirstStep && !_saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !draft.isFirstStep) _back();
      },
      child: Scaffold(
        backgroundColor: SozPalette.surface,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _TopBar(
                    draft: draft,
                    onBack: canGoBack && !_saving ? _back : null,
                    showBack: canGoBack,
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: tokens.motion(context, tokens.motionMedium),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween(
                            begin: const Offset(0.04, 0),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: _StepPage(
                        key: ValueKey(draft.step),
                        draft: draft,
                        saving: _saving,
                        onStartIntake: _startIntake,
                      ),
                    ),
                  ),
                  _BottomBar(
                    draft: draft,
                    saving: _saving,
                    saveFailed: _saveFailed,
                    editing: editing,
                    onContinue: _continue,
                    label: switch (draft.step) {
                      OnboardingStep.welcome => l10n.onboardingWelcomeAction,
                      OnboardingStep.intake =>
                        editing
                            ? l10n.onboardingSaveAction
                            : l10n.intakeOnboardingLater,
                      _ => l10n.commonContinue,
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.draft,
    required this.onBack,
    required this.showBack,
  });

  final OnboardingDraft draft;
  final VoidCallback? onBack;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.space2,
        tokens.space2,
        tokens.space5,
        0,
      ),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 48,
            child: showBack
                ? IconButton(
                    key: const ValueKey('onboarding-back'),
                    tooltip: l10n.commonBack,
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                  )
                : null,
          ),
          Expanded(
            child: Semantics(
              label: l10n.onboardingStepSemantics(
                draft.stepNumber,
                OnboardingDraft.stepCount,
              ),
              child: ExcludeSemantics(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final step in OnboardingStep.values)
                      _Dot(
                        active: step == draft.step,
                        done: step.index < draft.step.index,
                      ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(
            width: 48,
            child: Text(
              '${draft.stepNumber}/${OnboardingDraft.stepCount}',
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: SozPalette.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.active, required this.done});

  final bool active;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: AnimatedContainer(
        duration: tokens.motion(context, tokens.motionMedium),
        width: active ? 26 : 10,
        height: 10,
        decoration: BoxDecoration(
          color: active
              ? SozPalette.violet
              : done
              ? SozPalette.mint
              : SozPalette.line,
          borderRadius: BorderRadius.circular(5),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.draft,
    required this.saving,
    required this.saveFailed,
    required this.editing,
    required this.onContinue,
    required this.label,
  });

  final OnboardingDraft draft;
  final bool saving;
  final bool saveFailed;
  final bool editing;
  final VoidCallback onContinue;
  final String label;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final needsConsent =
        draft.step == OnboardingStep.privacy && !draft.acceptLocalProfile;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.space5,
        tokens.space3,
        tokens.space5,
        tokens.space4,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (saveFailed) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                l10n.onboardingSaveError,
                key: const ValueKey('onboarding-save-error'),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: SozPalette.danger,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(height: tokens.space2),
          ] else if (needsConsent) ...[
            Text(
              l10n.onboardingConsentRequired,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: SozPalette.muted),
            ),
            SizedBox(height: tokens.space2),
          ],
          FilledButton(
            key: const ValueKey('onboarding-continue'),
            onPressed: !draft.canContinue || saving ? null : onContinue,
            child: saving
                ? SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                      semanticsLabel: l10n.onboardingSaving,
                    ),
                  )
                : Text(label),
          ),
        ],
      ),
    );
  }
}

class _StepPage extends ConsumerWidget {
  const _StepPage({
    super.key,
    required this.draft,
    required this.saving,
    required this.onStartIntake,
  });

  final OnboardingDraft draft;
  final bool saving;
  final VoidCallback onStartIntake;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final notifier = ref.read(onboardingDraftProvider.notifier);
    final (title, body, palette, icon) = switch (draft.step) {
      OnboardingStep.welcome => (
        l10n.onboardingWelcomeTitle,
        l10n.onboardingWelcomeBody,
        PlanetPalette.violet,
        Icons.record_voice_over_rounded,
      ),
      OnboardingStep.language => (
        l10n.onboardingLanguageTitle,
        l10n.onboardingLanguageBody,
        PlanetPalette.sky,
        Icons.translate_rounded,
      ),
      OnboardingStep.age => (
        l10n.onboardingAgeTitle,
        l10n.onboardingAgeBody,
        PlanetPalette.mint,
        Icons.cake_rounded,
      ),
      OnboardingStep.goal => (
        l10n.onboardingGoalTitle,
        l10n.onboardingGoalBody,
        PlanetPalette.coral,
        Icons.flag_rounded,
      ),
      OnboardingStep.privacy => (
        l10n.onboardingPrivacyTitle,
        l10n.onboardingPrivacyBody,
        PlanetPalette.teal,
        Icons.shield_rounded,
      ),
      OnboardingStep.target => (
        l10n.onboardingTargetTitle,
        l10n.onboardingTargetBody,
        PlanetPalette.orange,
        Icons.timer_rounded,
      ),
      OnboardingStep.portrait => (
        l10n.onboardingPortraitTitle,
        l10n.onboardingPortraitBody,
        PlanetPalette.sun,
        Icons.face_rounded,
      ),
      OnboardingStep.intake => (
        l10n.intakeOnboardingTitle,
        l10n.intakeOnboardingBody,
        PlanetPalette.pink,
        Icons.favorite_rounded,
      ),
    };
    return ListView(
      padding: EdgeInsets.fromLTRB(
        tokens.space5,
        tokens.space3,
        tokens.space5,
        tokens.space4,
      ),
      children: [
        OnboardingIllustration(palette: palette, icon: icon),
        SizedBox(height: tokens.space4),
        Semantics(header: true, child: Text(title, style: text.headlineMedium)),
        SizedBox(height: tokens.space2),
        Text(body, style: text.bodyLarge?.copyWith(color: SozPalette.muted)),
        SizedBox(height: tokens.space5),
        switch (draft.step) {
          OnboardingStep.welcome => const _WelcomeFacts(),
          OnboardingStep.language => const _LanguageChoices(),
          OnboardingStep.age => _AgeChoices(draft: draft, notifier: notifier),
          OnboardingStep.goal => _GoalChoices(draft: draft, notifier: notifier),
          OnboardingStep.privacy => _PrivacyStep(
            draft: draft,
            notifier: notifier,
            saving: saving,
          ),
          OnboardingStep.target => _TargetStep(
            draft: draft,
            notifier: notifier,
            saving: saving,
          ),
          OnboardingStep.portrait => _PortraitStep(
            draft: draft,
            notifier: notifier,
          ),
          OnboardingStep.intake => FilledButton(
            key: const ValueKey('onboarding-intake-start'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: saving ? null : onStartIntake,
            child: Text(l10n.intakeOnboardingStart),
          ),
        },
      ],
    );
  }
}

class _WelcomeFacts extends StatelessWidget {
  const _WelcomeFacts();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        InfoRow(
          icon: Icons.science_rounded,
          color: SozPalette.violet,
          title: l10n.onboardingWelcomeEvidenceTitle,
          body: l10n.onboardingWelcomeEvidenceBody,
        ),
        InfoRow(
          icon: Icons.healing_rounded,
          color: SozPalette.coral,
          title: l10n.onboardingWelcomeNotTherapyTitle,
          body: l10n.onboardingWelcomeNotTherapyBody,
        ),
        InfoRow(
          icon: Icons.groups_rounded,
          color: SozPalette.mint,
          title: l10n.onboardingWelcomeSlpTitle,
          body: l10n.onboardingWelcomeSlpBody,
        ),
        InfoRow(
          icon: Icons.spa_rounded,
          color: SozPalette.sky,
          title: l10n.onboardingWelcomePaceTitle,
          body: l10n.onboardingWelcomePaceBody,
        ),
      ],
    );
  }
}

class _LanguageChoices extends ConsumerWidget {
  const _LanguageChoices();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final active = Localizations.localeOf(context).languageCode;
    Future<void> select(AppLanguage language) async {
      try {
        await ref.read(appLanguageProvider.notifier).select(language);
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.onboardingSaveError)));
        }
      }
    }

    return Column(
      children: [
        OnboardingChoiceCard(
          key: const ValueKey('onboarding-lang-tr'),
          badge: 'TR',
          color: SozPalette.coral,
          title: l10n.commonLanguageTurkish,
          selected: active == 'tr',
          onTap: () => select(AppLanguage.tr),
        ),
        OnboardingChoiceCard(
          key: const ValueKey('onboarding-lang-en'),
          badge: 'EN',
          color: SozPalette.sky,
          title: l10n.commonLanguageEnglish,
          selected: active == 'en',
          onTap: () => select(AppLanguage.en),
        ),
      ],
    );
  }
}

class _AgeChoices extends StatelessWidget {
  const _AgeChoices({required this.draft, required this.notifier});

  final OnboardingDraft draft;
  final OnboardingNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OnboardingChoiceCard(
          key: const ValueKey('onboarding-age-adult'),
          icon: Icons.person_rounded,
          color: SozPalette.violet,
          title: AgeGroup.adult.label(l10n),
          subtitle: l10n.onboardingAgeAdultHint,
          selected: draft.ageGroup == AgeGroup.adult,
          onTap: () => notifier.selectAge(AgeGroup.adult),
        ),
        OnboardingChoiceCard(
          key: const ValueKey('onboarding-age-minor'),
          icon: Icons.child_care_rounded,
          color: SozPalette.orange,
          title: AgeGroup.minor.label(l10n),
          subtitle: l10n.onboardingAgeMinorHint,
          selected: draft.ageGroup == AgeGroup.minor,
          onTap: () => notifier.selectAge(AgeGroup.minor),
        ),
        if (draft.ageGroup == AgeGroup.minor) ...[
          SizedBox(height: tokens.space1),
          InfoCallout(
            key: const ValueKey('onboarding-minor-notice'),
            icon: Icons.shield_rounded,
            color: SozPalette.warning,
            background: SozPalette.warningSoft,
            text: l10n.onboardingAgeMinorNotice,
          ),
        ],
      ],
    );
  }
}

class _GoalChoices extends StatelessWidget {
  const _GoalChoices({required this.draft, required this.notifier});

  final OnboardingDraft draft;
  final OnboardingNotifier notifier;

  static const _colors = {
    PracticeGoal.phone: SozPalette.sky,
    PracticeGoal.work: SozPalette.violet,
    PracticeGoal.daily: SozPalette.orange,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        for (final goal in PracticeGoal.values)
          OnboardingChoiceCard(
            key: ValueKey('onboarding-goal-${goal.name}'),
            icon: goal.icon,
            color: _colors[goal]!,
            title: goal.label(l10n),
            subtitle: goal.description(l10n),
            selected: draft.goal == goal,
            onTap: () => notifier.selectGoal(goal),
          ),
      ],
    );
  }
}

class _PrivacyStep extends StatelessWidget {
  const _PrivacyStep({
    required this.draft,
    required this.notifier,
    required this.saving,
  });

  final OnboardingDraft draft;
  final OnboardingNotifier notifier;
  final bool saving;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PrivacySummary(),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const ValueKey('onboarding-read-notice'),
            onPressed: () => showPrivacyNotice(context),
            icon: const Icon(Icons.policy_rounded, size: 20),
            label: Text(l10n.profileReadNotice),
          ),
        ),
        SizedBox(height: tokens.space3),
        Material(
          color: draft.acceptLocalProfile
              ? SozPalette.successSoft
              : SozPalette.card,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.radiusMd),
            side: BorderSide(
              color: draft.acceptLocalProfile
                  ? SozPalette.success
                  : SozPalette.line,
              width: 1.5,
            ),
          ),
          child: CheckboxListTile(
            key: const ValueKey('onboarding-local-profile-consent'),
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(l10n.onboardingConsentTitle),
            subtitle: Text(l10n.onboardingConsentBody),
            value: draft.acceptLocalProfile,
            onChanged: saving ? null : notifier.setProfileConsent,
          ),
        ),
        SizedBox(height: tokens.space5),
        Semantics(
          header: true,
          child: Text(l10n.onboardingOptionalTitle, style: text.titleMedium),
        ),
        SizedBox(height: tokens.space1),
        Text(
          l10n.onboardingOptionalBody,
          style: text.bodyMedium?.copyWith(color: SozPalette.muted),
        ),
        SizedBox(height: tokens.space3),
        PrivacyControls(
          isAdult: draft.isAdult,
          localAudioAllowed: draft.allowLocalAudio,
          speechAnalysisAllowed: draft.allowSpeechAnalysis,
          onLocalAudioChanged: saving ? null : notifier.setLocalAudio,
          onSpeechAnalysisChanged: saving ? null : notifier.setSpeechAnalysis,
        ),
      ],
    );
  }
}

class _TargetStep extends ConsumerWidget {
  const _TargetStep({
    required this.draft,
    required this.notifier,
    required this.saving,
  });

  final OnboardingDraft draft;
  final OnboardingNotifier notifier;
  final bool saving;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stored = ref.watch(progressProvider).asData?.value.weeklyTarget;
    return WeeklyTargetOptions(
      selected: draft.weeklyTarget ?? stored ?? PracticeProgress.defaultTarget,
      onSelected: saving ? null : notifier.selectWeeklyTarget,
    );
  }
}

class _PortraitStep extends ConsumerStatefulWidget {
  const _PortraitStep({required this.draft, required this.notifier});

  final OnboardingDraft draft;
  final OnboardingNotifier notifier;

  @override
  ConsumerState<_PortraitStep> createState() => _PortraitStepState();
}

class _PortraitStepState extends ConsumerState<_PortraitStep> {
  late final _name = TextEditingController(
    text: widget.draft.displayName ?? '',
  );
  late final _birth = TextEditingController(text: widget.draft.birthDateText);
  late Uint8List? _photo = widget.draft.portraitPng;
  String? _photoError;
  var _picking = false;

  @override
  void dispose() {
    _name.dispose();
    _birth.dispose();
    super.dispose();
  }

  String? _nameError() {
    final error = validateDisplayName(_name.text);
    if (error != DisplayNameError.tooLong || error == null) return null;
    return error.message(context.l10n);
  }

  void _publish() {
    final name = _name.text.trim();
    final date = _birth.text.trim();
    widget.notifier.setPortrait(
      displayName: name.isEmpty ? null : name,
      clearName: name.isEmpty,
      birthDateText: date,
      clearBirthDate: date.isEmpty,
    );
  }

  Future<void> _pick() async {
    if (_picking) return;
    setState(() {
      _picking = true;
      _photoError = null;
    });
    try {
      final result = await pickPortrait();
      if (!mounted) return;
      switch (result) {
        case PortraitCancelled():
          return;
        case PortraitFailed():
          setState(() => _photoError = context.l10n.onboardingPortraitError);
          return;
        case PortraitReady(:final png):
          setState(() => _photo = png);
          widget.notifier.setPortrait(portraitPng: png);
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: PortraitAvatar(
            bytes: _photo,
            name: _name.text,
            size: 96,
            busy: _picking,
          ),
        ),
        SizedBox(height: tokens.space3),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: tokens.space2,
          runSpacing: tokens.space2,
          children: [
            OutlinedButton.icon(
              key: const ValueKey('onboarding-portrait-pick'),
              onPressed: _picking ? null : _pick,
              icon: const Icon(Icons.add_a_photo_rounded),
              label: Text(l10n.onboardingPortraitPick),
            ),
            if (_photo != null)
              TextButton(
                key: const ValueKey('onboarding-portrait-clear'),
                onPressed: () {
                  setState(() {
                    _photo = null;
                    _photoError = null;
                  });
                  widget.notifier.setPortrait(clearPortrait: true);
                },
                child: Text(l10n.onboardingPortraitClear),
              ),
          ],
        ),
        if (_photoError case final error?) ...[
          SizedBox(height: tokens.space3),
          Semantics(
            liveRegion: true,
            child: InfoCallout(
              key: const ValueKey('onboarding-portrait-error'),
              icon: Icons.error_rounded,
              text: error,
              color: SozPalette.danger,
              background: SozPalette.dangerSoft,
            ),
          ),
        ],
        SizedBox(height: tokens.space5),
        TextField(
          key: const ValueKey('onboarding-portrait-name'),
          controller: _name,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => _publish(),
          decoration: InputDecoration(
            labelText: l10n.profileNameLabel,
            errorText: _nameError(),
            errorMaxLines: 2,
          ),
        ),
        SizedBox(height: tokens.space3),
        BirthDateField(
          controller: _birth,
          fieldKey: const ValueKey('onboarding-birth-date'),
          calendarKey: const ValueKey('onboarding-birth-calendar'),
          onChanged: _publish,
        ),
        SizedBox(height: tokens.space4),
        TextButton(
          key: const ValueKey('onboarding-portrait-skip'),
          onPressed: widget.notifier.skipPortrait,
          child: Text(l10n.onboardingPortraitSkip),
        ),
      ],
    );
  }
}
