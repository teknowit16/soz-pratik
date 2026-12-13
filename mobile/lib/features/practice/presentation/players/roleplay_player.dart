import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/coach/coach.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import '../../domain/exercise_run.dart';

/// A short rehearsal of [RoleplaySpec.turns] turns with the AI partner, typed
/// or spoken. The partner is always the real AI; without consent the exercise
/// asks for it instead of faking replies.
class RoleplayPlayer extends ConsumerStatefulWidget {
  const RoleplayPlayer({super.key, required this.run, required this.spec});

  final ExerciseRun run;
  final RoleplaySpec spec;

  @override
  ConsumerState<RoleplayPlayer> createState() => _RoleplayPlayerState();
}

class _RoleplayPlayerState extends ConsumerState<RoleplayPlayer> {
  bool _finishing = false;

  ChatConfig _config(BuildContext context) => ChatConfig(
    locale: coachLocaleCode(context),
    mode: CoachMode.roleplay,
    scenario: widget.spec.scenario,
    opening: context.localized(widget.spec.opening),
    goal: context.localized(widget.spec.goal),
    focus: context.localized(widget.spec.focus),
    turns: widget.spec.turns,
  );

  Future<void> _send(ChatController controller, String text) async {
    if (!detectCoachCrisis(text)) {
      await ensureCoachConsent(context, ref);
      if (!mounted) return;
    }
    await controller.send(text);
  }

  Future<void> _allowAi(ChatController controller) async {
    if (!await ensureCoachConsent(context, ref, askAgain: true) || !mounted) {
      return;
    }
    await controller.retry();
  }

  Future<void> _enterCode(ChatController controller) async {
    if (!await showCoachCodeDialog(context, ref) || !mounted) return;
    await controller.retry();
  }

  void _finish() {
    if (_finishing) return;
    setState(() => _finishing = true);
    widget.run.finish();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final config = _config(context);
    final provider = chatControllerProvider(config);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final spec = widget.spec;
    final style = spec.scenario.style;
    final finished = state.phase == ChatPhase.finished;
    final focus = state.focus ?? context.localized(spec.focus);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: SozCard(
            color: SozPalette.violetSoft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CoachAvatar(style: style, size: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.coachRoleplayGoal(context.localized(spec.goal)),
                        style: text.titleSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SozPill(
                      label: l10n.coachFocusChipLabel(focus),
                      icon: Icons.tune_rounded,
                      color: SozPalette.violetDark,
                    ),
                    SozPill(
                      label: l10n.coachAiLabel,
                      icon: Icons.auto_awesome_rounded,
                      color: SozPalette.violetDark,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _TurnDots(
                  done: state.completedTurns.clamp(0, spec.turns),
                  total: spec.turns,
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: CoachTranscript(
            state: state,
            partnerName: l10n.scenarioPartner(spec.scenario),
            style: style,
            onRetry: () => controller.retry(),
            onAllowAi: () => _allowAi(controller),
            onEnterCode: () => _enterCode(controller),
            voiceConfig: config,
            trailing: [
              if (state.completedTurns == 0 && state.canType)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    l10n.coachSpeakAloudTip,
                    style: text.bodyMedium?.copyWith(color: SozPalette.muted),
                  ),
                ),
              if (finished)
                _WrapUpCard(
                  turns: spec.turns,
                  focus: focus,
                  onFinish: _finishing ? null : _finish,
                ),
            ],
          ),
        ),
        if (!finished)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: CoachComposer(
              config: config,
              enabled: state.canType,
              onSend: (value) => _send(controller, value),
              ensureConsent: () =>
                  ensureCoachConsent(context, ref, askAgain: true),
            ),
          ),
      ],
    );
  }
}

class _TurnDots extends StatelessWidget {
  const _TurnDots({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      label: l10n.coachRoleplayTurnProgress(done, total),
      child: ExcludeSemantics(
        child: Row(
          children: [
            for (var i = 0; i < total; i++)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: AnimatedContainer(
                  duration: context.tokens.motion(
                    context,
                    context.tokens.motionFast,
                  ),
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < done ? SozPalette.violet : Colors.transparent,
                    border: Border.all(color: SozPalette.violet, width: 2),
                  ),
                ),
              ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                l10n.coachRoleplayTurnProgress(done, total),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WrapUpCard extends StatelessWidget {
  const _WrapUpCard({
    required this.turns,
    required this.focus,
    required this.onFinish,
  });

  final int turns;
  final String focus;
  final VoidCallback? onFinish;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: SozCard(
        color: SozPalette.successSoft,
        child: Semantics(
          container: true,
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.celebration_rounded,
                    color: SozPalette.success,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.coachRoleplayWrapTitle,
                      style: text.titleLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(l10n.coachRoleplayWrapSummary(turns)),
              const SizedBox(height: 12),
              Text(l10n.coachRoleplayWrapWell, style: text.titleSmall),
              const SizedBox(height: 4),
              for (final line in [
                l10n.coachRoleplayWrapWell1,
                l10n.coachRoleplayWrapWell2,
                l10n.coachRoleplayWrapWell3,
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 18,
                        color: SozPalette.success,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(line)),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              Text(l10n.coachRoleplayWrapReminder(focus)),
              const SizedBox(height: 4),
              Text(l10n.coachRoleplayWrapNext),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onFinish,
                  child: Text(l10n.coachRoleplayFinish),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
