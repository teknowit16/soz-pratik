import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/audio/audio.dart';
import 'package:soz_pratik/features/coach/presentation/consent_sheet.dart';
import 'package:soz_pratik/features/profile/profile.dart';
import 'package:soz_pratik/features/voice/presentation/voice_take_panel.dart';

import '../application/intake_ai.dart';
import '../application/intake_controller.dart';
import '../domain/intake_answers.dart';
import '../domain/intake_ids.dart';
import '../domain/intake_narrative.dart';
import '../domain/intake_profile.dart';
import '../domain/intake_safety.dart';
import '../domain/intake_scores.dart';
import '../domain/intake_syllables.dart';
import 'intake_fields.dart';
import 'intake_labels.dart';
import 'intake_summary.dart';

/// One module at a time. Answers are written on each change.
class IntakeFlow extends ConsumerStatefulWidget {
  const IntakeFlow({super.key, required this.onFinished, required this.onHome});

  final VoidCallback onFinished;
  final VoidCallback onHome;

  @override
  ConsumerState<IntakeFlow> createState() => _IntakeFlowState();
}

class _IntakeFlowState extends ConsumerState<IntakeFlow> {
  bool _busy = false;
  bool _followupMissing = false;
  bool _transcribeFailed = false;

  String get _locale =>
      intakeProfileLocale(Localizations.localeOf(context).languageCode);

  Future<void> _edit(IntakeAnswers answers) =>
      ref.read(intakeSnapshotProvider.notifier).edit(answers);

  Future<void> _finish(IntakeAnswers answers) async {
    if (_busy) return;
    final l10n = context.l10n;
    final scores = IntakeScores.compute(answers);
    final summary = composeIntakeSummary(l10n, scores);
    final risky = intakeAnyRisk(answers.riskTexts);
    final client = ref.read(intakeAiClientProvider);
    IntakeNarrative? narrative;
    if (!risky && client != null) {
      setState(() => _busy = true);
      try {
        final allowed = await ensureCoachConsent(context, ref);
        if (allowed && mounted) {
          narrative = await client.analyze(
            locale: _locale,
            payload: intakeModelPayload(
              scores: scores.toJson(),
              note: answers.feelingsNote,
              questions: answers.followupQuestions,
              answers: answers.followupAnswers,
            ),
          );
        }
      } catch (_) {
        narrative = null;
      }
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    final saved = await ref
        .read(intakeSnapshotProvider.notifier)
        .complete(summary: summary, narrative: narrative);
    if (saved != null && mounted) widget.onFinished();
  }

  Future<void> _loadFollowups(IntakeAnswers answers) async {
    if (_busy || intakeAnyRisk(answers.riskTexts)) return;
    final client = ref.read(intakeAiClientProvider);
    if (client == null) {
      setState(() => _followupMissing = true);
      return;
    }
    final allowed = await ensureCoachConsent(context, ref);
    if (!allowed || !mounted) return;
    setState(() {
      _busy = true;
      _followupMissing = false;
    });
    try {
      final scores = IntakeScores.compute(answers);
      final questions = await client.followups(
        locale: _locale,
        payload: intakeModelPayload(
          scores: scores.toJson(),
          note: answers.feelingsNote,
          questions: const [],
          answers: const [],
        ),
      );
      if (!mounted) return;
      if (questions.isEmpty) {
        setState(() => _followupMissing = true);
      } else {
        await _edit(
          answers.copyWith(
            followupQuestions: questions,
            followupAnswers: const [],
          ),
        );
      }
    } catch (_) {
      if (mounted) setState(() => _followupMissing = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _transcribe({
    required IntakeAnswers answers,
    required String takeId,
    required bool reading,
  }) async {
    final client = ref.read(intakeTranscriberProvider);
    if (client == null) {
      setState(() => _transcribeFailed = true);
      return;
    }
    final allowed = await ensureCoachConsent(context, ref);
    if (!allowed || !mounted) return;
    setState(() {
      _busy = true;
      _transcribeFailed = false;
    });
    try {
      final store = ref.read(takeStoreProvider);
      final info = await store.find(takeId);
      if (info == null) {
        if (mounted) setState(() => _transcribeFailed = true);
        return;
      }
      final wav = await store.read(takeId);
      final text = await client.transcribe(wav: wav, locale: _locale);
      if (!mounted) return;
      final rate = syllablesPerMinute(
        syllables: syllablesForLocale(text, locale: _locale),
        duration: info.duration,
      );
      await _edit(
        reading
            ? answers.copyWith(readingTranscript: text, readingRate: rate)
            : answers.copyWith(
                spontaneousTranscript: text,
                spontaneousRate: rate,
              ),
      );
    } catch (_) {
      if (mounted) setState(() => _transcribeFailed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(intakeSnapshotProvider).asData?.value;
    final draft = snapshot?.draft;
    if (draft == null) {
      return Center(child: Text(context.l10n.intakeLoading));
    }
    final l10n = context.l10n;
    final tokens = context.tokens;
    final answers = draft.answers;
    final scores = IntakeScores.compute(answers);
    final risky = intakeAnyRisk(answers.riskTexts);
    return Column(
      children: [
        Expanded(
          child: ListView(
            key: const ValueKey('intake-flow'),
            padding: EdgeInsets.fromLTRB(
              tokens.space5,
              tokens.space4,
              tokens.space5,
              tokens.space4,
            ),
            children: [
              Text(
                l10n.intakeModuleStep(
                  draft.moduleIndex + 1,
                  IntakeModule.values.length,
                ),
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: SozPalette.muted),
              ),
              SizedBox(height: tokens.space2),
              Semantics(
                header: true,
                child: Text(
                  intakeModuleTitle(l10n, draft.module),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              SizedBox(height: tokens.space2),
              Text(
                intakeModuleBody(l10n, draft.module),
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: SozPalette.muted),
              ),
              SizedBox(height: tokens.space3),
              ..._module(
                module: draft.module,
                answers: answers,
                scores: scores,
                risky: risky,
              ),
              if (risky) ...[
                SizedBox(height: tokens.space3),
                _Notice(
                  key: const ValueKey('intake-crisis'),
                  title: l10n.intakeCrisisTitle,
                  body: l10n.intakeCrisisBody,
                  color: SozPalette.danger,
                ),
              ],
            ],
          ),
        ),
        _Bar(
          busy: _busy,
          isFirst: draft.isFirst,
          isLast: draft.isLast,
          onHome: widget.onHome,
          onBack: () => ref.read(intakeSnapshotProvider.notifier).back(),
          onSkip: () => ref.read(intakeSnapshotProvider.notifier).skip(),
          onNext: () => ref.read(intakeSnapshotProvider.notifier).next(),
          onFinish: () => _finish(answers),
        ),
      ],
    );
  }

  List<Widget> _module({
    required IntakeModule module,
    required IntakeAnswers answers,
    required IntakeScores scores,
    required bool risky,
  }) {
    final l10n = context.l10n;
    return switch (module) {
      IntakeModule.background => _background(l10n, answers, scores),
      IntakeModule.speech => _likert(
        l10n,
        prompt: l10n.intakeSpeechPrompt,
        items: [
          for (final item in SpeechItem.values)
            (
              intakeSpeechLabel(l10n, item),
              'speech-${item.name}',
              answers.speech[item],
              (int value) {
                _edit(
                  answers.copyWith(speech: {...answers.speech, item: value}),
                );
              },
            ),
        ],
        extraTitle: l10n.intakeClutterTitle,
        extra: [
          for (final item in ClutterItem.values)
            (
              intakeClutterLabel(l10n, item),
              'clutter-${item.name}',
              answers.clutter[item],
              (int value) {
                _edit(
                  answers.copyWith(clutter: {...answers.clutter, item: value}),
                );
              },
            ),
        ],
      ),
      IntakeModule.severity => _severity(l10n, answers),
      IntakeModule.avoidance => _likert(
        l10n,
        prompt: l10n.intakeSpeechPrompt,
        items: [
          for (final item in AvoidanceItem.values)
            (
              intakeAvoidanceLabel(l10n, item),
              'avoid-${item.name}',
              answers.avoidance[item],
              (int value) => _edit(
                answers.copyWith(
                  avoidance: {...answers.avoidance, item: value},
                ),
              ),
            ),
        ],
      ),
      IntakeModule.feelings => _feelings(l10n, answers),
      IntakeModule.impact => _impact(l10n, answers),
      IntakeModule.sample => _sample(l10n, answers),
      IntakeModule.followup => _followup(l10n, answers, risky),
    };
  }

  List<Widget> _background(
    AppLocalizations l10n,
    IntakeAnswers answers,
    IntakeScores scores,
  ) => [
    IntakePrompt(l10n.intakeOnsetLabel),
    for (final value in OnsetAge.values)
      IntakeOption(
        key: ValueKey('intake-onset-${value.name}'),
        label: intakeOnsetLabel(l10n, value),
        selected: answers.onset == value,
        onPressed: () => _edit(answers.copyWith(onset: value)),
      ),
    IntakePrompt(l10n.intakeFamilyLabel),
    for (final value in FamilyHistory.values)
      IntakeOption(
        key: ValueKey('intake-family-${value.name}'),
        label: intakeFamilyLabel(l10n, value),
        selected: answers.family == value,
        onPressed: () => _edit(answers.copyWith(family: value)),
      ),
    IntakePrompt(l10n.intakeTherapyLabel),
    for (final value in TherapyHistory.values)
      IntakeOption(
        key: ValueKey('intake-therapy-${value.name}'),
        label: intakeTherapyLabel(l10n, value),
        selected: answers.therapy == value,
        onPressed: () => _edit(answers.copyWith(therapy: value)),
      ),
    IntakePrompt(l10n.intakeSlpLabel),
    IntakeOption(
      key: const ValueKey('intake-slp-yes'),
      label: l10n.intakeYes,
      selected: answers.currentSlp == true,
      onPressed: () => _edit(answers.copyWith(currentSlp: true)),
    ),
    IntakeOption(
      key: const ValueKey('intake-slp-no'),
      label: l10n.intakeNo,
      selected: answers.currentSlp == false,
      onPressed: () => _edit(answers.copyWith(currentSlp: false)),
    ),
    IntakePrompt(l10n.intakeLanguagesLabel),
    for (final code in const ['tr', 'en', 'other'])
      IntakeOption(
        key: ValueKey('intake-lang-$code'),
        label: switch (code) {
          'tr' => l10n.intakeLanguageTr,
          'en' => l10n.intakeLanguageEn,
          _ => l10n.intakeLanguageOther,
        },
        selected: answers.languages.contains(code),
        onPressed: () {
          final next = {...answers.languages};
          if (!next.add(code)) next.remove(code);
          _edit(answers.copyWith(languages: next));
        },
      ),
    IntakePrompt(l10n.intakeSupportLabel),
    for (final value in IntakeSupport.values)
      IntakeOption(
        key: ValueKey('intake-support-${value.name}'),
        label: intakeSupportLabel(l10n, value),
        selected: answers.support == value,
        onPressed: () => _edit(answers.copyWith(support: value)),
      ),
    IntakePrompt(l10n.intakeRedFlagsLabel),
    for (final value in IntakeRedFlag.values)
      IntakeOption(
        key: ValueKey('intake-flag-${value.name}'),
        label: intakeRedFlagLabel(l10n, value),
        selected: answers.redFlags.contains(value),
        onPressed: () {
          final next = {...answers.redFlags};
          if (!next.add(value)) next.remove(value);
          _edit(answers.copyWith(redFlags: next));
        },
      ),
    if (scores.needsReferral)
      _Notice(
        key: const ValueKey('intake-referral'),
        title: l10n.intakeReferralTitle,
        body: l10n.intakeReferralBody,
        color: SozPalette.warning,
      ),
  ];

  List<Widget> _likert(
    AppLocalizations l10n, {
    required String prompt,
    required List<(String, String, int?, ValueChanged<int>)> items,
    String? extraTitle,
    List<(String, String, int?, ValueChanged<int>)> extra = const [],
  }) => [
    for (final (label, key, value, onChanged) in items) ...[
      IntakePrompt(label),
      Text(prompt, style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 8),
      IntakeScale(
        keyPrefix: key,
        value: value,
        max: 3,
        labelFor: (n) => intakeFrequencyLabel(l10n, n),
        onChanged: onChanged,
      ),
    ],
    if (extraTitle != null) ...[
      IntakePrompt(extraTitle),
      for (final (label, key, value, onChanged) in extra) ...[
        Text(label, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        IntakeScale(
          keyPrefix: key,
          value: value,
          max: 3,
          labelFor: (n) => intakeFrequencyLabel(l10n, n),
          onChanged: onChanged,
        ),
      ],
    ],
  ];

  List<Widget> _severity(AppLocalizations l10n, IntakeAnswers answers) => [
    Text(l10n.intakeCamperdownHelp),
    for (final (label, key, value, write)
        in <(String, String, int?, void Function(int))>[
          (
            l10n.intakeSeverityTypical,
            'severity-typical',
            answers.severityTypical,
            (n) => _edit(answers.copyWith(severityTypical: n)),
          ),
          (
            l10n.intakeSeverityBest,
            'severity-best',
            answers.severityBest,
            (n) => _edit(answers.copyWith(severityBest: n)),
          ),
          (
            l10n.intakeSeverityWorst,
            'severity-worst',
            answers.severityWorst,
            (n) => _edit(answers.copyWith(severityWorst: n)),
          ),
        ]) ...[
      IntakePrompt(label),
      IntakeScale(
        keyPrefix: key,
        value: value,
        max: 8,
        labelFor: (n) => '$n',
        onChanged: write,
      ),
    ],
    IntakePrompt(l10n.intakeSituationsLabel),
    for (final situation in IntakeSituation.values) ...[
      Text(intakeSituationLabel(l10n, situation)),
      const SizedBox(height: 8),
      IntakeScale(
        keyPrefix: 'situation-${situation.name}',
        value: answers.situations[situation],
        max: 8,
        labelFor: (n) => '$n',
        onChanged: (n) => _edit(
          answers.copyWith(situations: {...answers.situations, situation: n}),
        ),
      ),
    ],
  ];

  List<Widget> _feelings(AppLocalizations l10n, IntakeAnswers answers) => [
    for (final item in FeelingItem.values) ...[
      IntakePrompt(intakeFeelingLabel(l10n, item)),
      IntakeScale(
        keyPrefix: 'feeling-${item.name}',
        value: answers.feelings[item],
        max: 3,
        labelFor: (n) => intakeIntensityLabel(l10n, n),
        onChanged: (n) =>
            _edit(answers.copyWith(feelings: {...answers.feelings, item: n})),
      ),
    ],
    IntakePrompt(l10n.intakePhqTitle),
    Text(l10n.intakePhqInterest),
    IntakeScale(
      keyPrefix: 'phq-interest',
      value: answers.phqInterest,
      labelFor: (n) => intakeDaysLabel(l10n, n),
      onChanged: (n) => _edit(answers.copyWith(phqInterest: n)),
    ),
    Text(l10n.intakePhqMood),
    IntakeScale(
      keyPrefix: 'phq-mood',
      value: answers.phqMood,
      labelFor: (n) => intakeDaysLabel(l10n, n),
      onChanged: (n) => _edit(answers.copyWith(phqMood: n)),
    ),
    IntakePrompt(l10n.intakeGadTitle),
    Text(l10n.intakeGadNervous),
    IntakeScale(
      keyPrefix: 'gad-nervous',
      value: answers.gadNervous,
      labelFor: (n) => intakeDaysLabel(l10n, n),
      onChanged: (n) => _edit(answers.copyWith(gadNervous: n)),
    ),
    Text(l10n.intakeGadControl),
    IntakeScale(
      keyPrefix: 'gad-control',
      value: answers.gadControl,
      labelFor: (n) => intakeDaysLabel(l10n, n),
      onChanged: (n) => _edit(answers.copyWith(gadControl: n)),
    ),
    const SizedBox(height: 8),
    Text(
      l10n.intakeWellbeingNote,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: SozPalette.muted),
    ),
    const SizedBox(height: 12),
    IntakeNoteField(
      key: const ValueKey('intake-note'),
      value: answers.feelingsNote,
      label: l10n.intakeNoteLabel,
      hint: l10n.intakeNoteHint,
      maxLength: intakeNoteMaxChars,
      onChanged: (value) => _edit(answers.copyWith(feelingsNote: value)),
    ),
  ];

  List<Widget> _impact(AppLocalizations l10n, IntakeAnswers answers) => [
    for (final area in ImpactArea.values) ...[
      IntakePrompt(intakeImpactLabel(l10n, area)),
      IntakeScale(
        keyPrefix: 'impact-${area.name}',
        value: answers.impact[area],
        labelFor: (n) => intakeFrequencyLabel(l10n, n),
        onChanged: (n) =>
            _edit(answers.copyWith(impact: {...answers.impact, area: n})),
      ),
    ],
    IntakePrompt(l10n.intakeGoalsLabel),
    for (final goal in IntakeGoal.values)
      IntakeOption(
        key: ValueKey('intake-goal-${goal.name}'),
        label: intakeGoalLabel(l10n, goal),
        selected: answers.goals.contains(goal),
        onPressed: () {
          final next = {...answers.goals};
          if (!next.add(goal)) next.remove(goal);
          _edit(answers.copyWith(goals: next));
        },
      ),
    IntakePrompt(l10n.intakeReadinessLabel),
    for (final value in IntakeReadiness.values)
      IntakeOption(
        key: ValueKey('intake-ready-${value.name}'),
        label: intakeReadinessLabel(l10n, value),
        selected: answers.readiness == value,
        onPressed: () => _edit(answers.copyWith(readiness: value)),
      ),
    IntakePrompt(l10n.intakeTimeLabel),
    for (final value in PracticeTimePref.values)
      IntakeOption(
        key: ValueKey('intake-time-${value.name}'),
        label: intakeTimeLabel(l10n, value),
        selected: answers.practiceTime == value,
        onPressed: () => _edit(answers.copyWith(practiceTime: value)),
      ),
  ];

  List<Widget> _sample(AppLocalizations l10n, IntakeAnswers answers) {
    final adult = ref.watch(adultProfileProvider);
    final audio = ref.watch(localAudioAllowedProvider);
    final rate = answers.readingRate ?? answers.spontaneousRate;
    return [
      if (!adult)
        _Notice(
          key: const ValueKey('intake-sample-blocked'),
          title: l10n.intakeSampleMinor,
          body: l10n.intakeHomeDuration,
          color: SozPalette.sky,
        )
      else ...[
        Text(l10n.intakeSampleConsent),
        if (audio) ...[
          const SizedBox(height: 12),
          Text(
            l10n.intakeReadingTitle,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Text(l10n.intakeReadingPassage),
          const SizedBox(height: 8),
          VoiceTakePanel(
            takeId: intakeReadingTakeId,
            maxDuration: const Duration(minutes: 3),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            key: const ValueKey('intake-transcribe-reading'),
            style: intakeOutlinedStyle(),
            onPressed: _busy
                ? null
                : () => _transcribe(
                    answers: answers,
                    takeId: intakeReadingTakeId,
                    reading: true,
                  ),
            child: Text(
              _busy ? l10n.intakeTranscribeWorking : l10n.intakeTranscribe,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.intakeSpontaneousTitle,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Text(l10n.intakeSpontaneousPrompt),
          const SizedBox(height: 8),
          VoiceTakePanel(
            takeId: intakeSpontaneousTakeId,
            maxDuration: const Duration(seconds: 90),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            key: const ValueKey('intake-transcribe-speech'),
            style: intakeOutlinedStyle(),
            onPressed: _busy
                ? null
                : () => _transcribe(
                    answers: answers,
                    takeId: intakeSpontaneousTakeId,
                    reading: false,
                  ),
            child: Text(l10n.intakeTranscribe),
          ),
        ],
      ],
      if (_transcribeFailed)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(l10n.intakeTranscribeFailed),
        ),
      const SizedBox(height: 8),
      Text(
        rate == null
            ? l10n.intakeRateEmpty
            : l10n.intakeRateResult(rate.toStringAsFixed(1)),
      ),
      IntakePrompt(l10n.intakeSelfRateLabel),
      IntakeScale(
        keyPrefix: 'sample-rate',
        value: answers.sampleRating,
        max: 8,
        labelFor: (n) => '$n',
        onChanged: (n) => _edit(answers.copyWith(sampleRating: n)),
      ),
    ];
  }

  List<Widget> _followup(
    AppLocalizations l10n,
    IntakeAnswers answers,
    bool risky,
  ) {
    if (risky) {
      return [Text(l10n.intakeFollowupCrisis)];
    }
    final questions = answers.followupQuestions;
    return [
      Text(l10n.intakeFollowupIntro),
      const SizedBox(height: 12),
      if (questions.isEmpty)
        FilledButton(
          key: const ValueKey('intake-followup-load'),
          style: intakeFilledStyle(),
          onPressed: _busy ? null : () => _loadFollowups(answers),
          child: Text(
            _busy ? l10n.intakeTranscribeWorking : l10n.intakeFollowupLoad,
          ),
        ),
      if (_followupMissing) Text(l10n.intakeFollowupMissing),
      for (var index = 0; index < questions.length; index++) ...[
        IntakePrompt(questions[index]),
        IntakeNoteField(
          key: ValueKey('intake-followup-$index'),
          value: index < answers.followupAnswers.length
              ? answers.followupAnswers[index]
              : '',
          label: l10n.intakeNoteLabel,
          hint: l10n.intakeFollowupHint,
          onChanged: (value) {
            final next = [
              for (var i = 0; i < questions.length; i++)
                i < answers.followupAnswers.length
                    ? answers.followupAnswers[i]
                    : '',
            ];
            next[index] = value;
            _edit(answers.copyWith(followupAnswers: next));
          },
        ),
      ],
    ];
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    super.key,
    required this.title,
    required this.body,
    required this.color,
  });

  final String title;
  final String body;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(tokens.radiusLg),
        ),
        child: Padding(
          padding: EdgeInsets.all(tokens.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              SizedBox(height: tokens.space1),
              Text(body),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.busy,
    required this.isFirst,
    required this.isLast,
    required this.onHome,
    required this.onBack,
    required this.onSkip,
    required this.onNext,
    required this.onFinish,
  });

  final bool busy;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onHome;
  final VoidCallback onBack;
  final VoidCallback onSkip;
  final VoidCallback onNext;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return Material(
      color: SozPalette.surface,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          tokens.space5,
          tokens.space2,
          tokens.space5,
          tokens.space4,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!isFirst)
              OutlinedButton(
                key: const ValueKey('intake-back'),
                style: intakeOutlinedStyle(),
                onPressed: busy ? null : onBack,
                child: Text(l10n.commonBack),
              ),
            if (isFirst)
              OutlinedButton(
                key: const ValueKey('intake-home'),
                style: intakeOutlinedStyle(),
                onPressed: busy ? null : onHome,
                child: Text(l10n.commonBack),
              ),
            SizedBox(height: tokens.space2),
            OutlinedButton(
              key: const ValueKey('intake-skip'),
              style: intakeOutlinedStyle(),
              onPressed: busy ? null : onSkip,
              child: Text(l10n.commonSkip),
            ),
            SizedBox(height: tokens.space2),
            FilledButton(
              key: ValueKey(isLast ? 'intake-finish' : 'intake-next'),
              style: intakeFilledStyle(),
              onPressed: busy ? null : (isLast ? onFinish : onNext),
              child: Text(isLast ? l10n.commonFinish : l10n.commonContinue),
            ),
          ],
        ),
      ),
    );
  }
}
