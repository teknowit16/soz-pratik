import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import '../application/coach_providers.dart';
import '../application/session_review_controller.dart';
import '../domain/coach_scenarios.dart';
import 'consent_sheet.dart';
import 'widgets/coach_avatar.dart';

/// Landing view of the Coach tab: AI status, free chat and the ten scenarios.
class CoachScenarioPicker extends ConsumerWidget {
  const CoachScenarioPicker({
    super.key,
    required this.onOpenScenario,
    required this.onOpenFreeChat,
  });

  final ValueChanged<RoleplayScenario> onOpenScenario;
  final VoidCallback onOpenFreeChat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final twoColumns = constraints.maxWidth >= 560;
        final cardWidth = twoColumns
            ? (constraints.maxWidth - 40 - gap) / 2
            : constraints.maxWidth - 40;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Semantics(
              header: true,
              child: Text(l10n.coachTabTitle, style: text.headlineMedium),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.coachTabSubtitle,
              style: text.bodyLarge?.copyWith(color: SozPalette.muted),
            ),
            const SizedBox(height: 16),
            const _AiStatusCard(),
            const _NextStepsCard(),
            const SizedBox(height: 20),
            SectionHeader(title: l10n.coachPickScenario),
            Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                SizedBox(
                  width: cardWidth,
                  child: _ScenarioCard(
                    key: const ValueKey('coach-free-chat'),
                    style: freeChatStyle,
                    title: l10n.coachFreeChatTitle,
                    blurb: l10n.coachFreeChatBlurb,
                    onTap: onOpenFreeChat,
                  ),
                ),
                for (final scenario in RoleplayScenario.values)
                  SizedBox(
                    width: cardWidth,
                    child: _ScenarioCard(
                      key: ValueKey('coach-scenario-${scenario.name}'),
                      style: scenario.style,
                      title: l10n.scenarioTitle(scenario),
                      blurb: l10n.scenarioBlurb(scenario),
                      onTap: () => onOpenScenario(scenario),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _ScenarioCard extends StatelessWidget {
  const _ScenarioCard({
    super.key,
    required this.style,
    required this.title,
    required this.blurb,
    required this.onTap,
  });

  final CoachScenarioStyle style;
  final String title;
  final String blurb;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final difficulty = l10n.difficultyLabel(style.difficulty);
    return SozCard(
      onTap: onTap,
      semanticLabel: '$title. $blurb ${l10n.coachDifficultyLabel(difficulty)}',
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CoachAvatar(style: style, size: 52),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    blurb,
                    style: text.bodySmall?.copyWith(color: SozPalette.muted),
                  ),
                  const SizedBox(height: 8),
                  SozPill(
                    label: difficulty,
                    icon: Icons.signal_cellular_alt_rounded,
                    color: switch (style.difficulty) {
                      1 => SozPalette.success,
                      2 => SozPalette.warning,
                      _ => SozPalette.danger,
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NextStepsCard extends ConsumerWidget {
  const _NextStepsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final steps =
        ref
            .watch(sessionReviewsProvider)
            .asData
            ?.value
            .firstOrNull
            ?.nextSteps ??
        const <String>[];
    if (steps.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: SozCard(
        key: const ValueKey('coach-next-steps'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.coachNextStepsTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final step in steps) Text(step),
          ],
        ),
      ),
    );
  }
}

class _AiStatusCard extends ConsumerWidget {
  const _AiStatusCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final consent = ref.watch(coachConsentProvider).value;
    final (title, body, color) = switch (consent?.granted) {
      true => (
        l10n.coachAiStatusOnTitle,
        l10n.coachAiStatusOnBody,
        SozPalette.success,
      ),
      false => (
        l10n.coachAiStatusOffTitle,
        l10n.coachAiStatusOffBody,
        SozPalette.muted,
      ),
      null => (
        l10n.coachAiStatusUndecidedTitle,
        l10n.coachAiStatusUndecidedBody,
        SozPalette.violet,
      ),
    };
    return SozCard(
      color: SozPalette.violetSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.auto_awesome_rounded, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Semantics(
                  container: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: text.titleMedium),
                      const SizedBox(height: 2),
                      Text(body, style: text.bodyMedium),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: () => showCoachConsentSheet(context),
              child: Text(l10n.coachAiManage),
            ),
          ),
        ],
      ),
    );
  }
}
