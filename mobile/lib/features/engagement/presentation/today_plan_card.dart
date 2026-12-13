import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/journey/application/journey_providers.dart';
import 'package:soz_pratik/features/journey/domain/journey_models.dart';

import '../application/engagement_controller.dart';
import '../domain/engagement_view.dart';
import '../domain/today_plan.dart';
import 'engagement_labels.dart';

/// Today's dose, the next exercise and one coach idea, for the journey tab.
class TodayPlanCard extends ConsumerWidget {
  const TodayPlanCard({super.key, required this.onOpenLevel});

  final ValueChanged<JourneyLevel> onOpenLevel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(engagementControllerProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: switch (plan) {
        AsyncData(:final value) => _Plan(view: value, onOpenLevel: onOpenLevel),
        AsyncError() => const _PlanStatus(failed: true),
        _ => const _PlanStatus(failed: false),
      },
    );
  }
}

class _PlanStatus extends ConsumerWidget {
  const _PlanStatus({required this.failed});

  final bool failed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return SozCard(
      key: const ValueKey('engagement-plan-status'),
      child: failed
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.engagementPlanError),
                SizedBox(height: tokens.space3),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    onPressed: () =>
                        ref.invalidate(engagementControllerProvider),
                    child: Text(l10n.engagementPlanRetry),
                  ),
                ),
              ],
            )
          : Text(l10n.engagementPlanLoading),
    );
  }
}

class _Plan extends ConsumerWidget {
  const _Plan({required this.view, required this.onOpenLevel});

  final EngagementView view;
  final ValueChanged<JourneyLevel> onOpenLevel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final catalog = ref.watch(journeyCatalogProvider).asData?.value;
    final next = view.today.next;
    final level = next == null ? null : catalog?.level(next.levelId);
    final exercise = next == null ? null : catalog?.exercise(next.exerciseId);
    final restart = view.showWelcome || view.streak.gentleRestart;
    final title = exercise == null ? null : context.localized(exercise.title);

    void open() {
      if (level != null) onOpenLevel(level);
    }

    if (view.memory.planCollapsed) {
      return _CollapsedPlan(attention: _planNeedsAttention(view));
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 340),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (view.showReminderBanner && !view.showWelcome)
            Padding(
              padding: EdgeInsets.only(bottom: tokens.space2),
              child: _ReminderNote(canStart: level != null, onStart: open),
            ),
          SozCard(
            key: const ValueKey('engagement-today'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          view.showWelcome
                              ? l10n.engagementWelcomeTitle
                              : l10n.engagementTodayTitle,
                          style: text.titleLarge,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('engagement-plan-close'),
                      tooltip: l10n.engagementPlanClose,
                      onPressed: () => ref
                          .read(engagementControllerProvider.notifier)
                          .setPlanCollapsed(true),
                      icon: const Icon(Icons.close_rounded),
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                    ),
                  ],
                ),
                if (view.showWelcome) ...[
                  Text(l10n.engagementWelcomeBody),
                  TextButton(
                    key: const ValueKey('engagement-welcome-dismiss'),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: () => ref
                        .read(engagementControllerProvider.notifier)
                        .dismissWelcome(),
                    child: Text(l10n.engagementWelcomeDismiss),
                  ),
                ],
                SizedBox(height: tokens.space2),
                Semantics(
                  label: l10n.engagementDoseSemantics(
                    view.today.todayMinutes,
                    view.today.dailyGoalMinutes,
                  ),
                  child: ExcludeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.engagementDoseLabel(
                            view.today.todayMinutes,
                            view.today.dailyGoalMinutes,
                          ),
                          key: const ValueKey('engagement-dose'),
                          style: text.titleMedium,
                        ),
                        SizedBox(height: tokens.space1),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: view.today.doseFraction,
                            minHeight: 8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (view.today.doseMet) ...[
                  SizedBox(height: tokens.space2),
                  Text(l10n.engagementDoseMet, style: text.bodyMedium),
                ],
                if (view.streak.freezeSavedYesterday) ...[
                  SizedBox(height: tokens.space2),
                  Text(l10n.engagementFreezeUsed),
                ] else if (view.streak.freezeBalance > 0) ...[
                  SizedBox(height: tokens.space2),
                  Text(l10n.engagementFreezeReady(view.streak.freezeBalance)),
                ],
                if (view.streak.gentleRestart && !view.showWelcome) ...[
                  SizedBox(height: tokens.space2),
                  Text(l10n.engagementGentleRestart),
                ],
                SizedBox(height: tokens.space3),
                if (title == null)
                  Text(
                    catalog == null
                        ? l10n.engagementPlanLoading
                        : l10n.engagementNoExercise,
                    style: text.bodyMedium,
                  )
                else ...[
                  Text(
                    l10n.engagementNextExercise(title),
                    style: text.titleSmall,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (next?.kind == NextPracticeKind.replay) ...[
                    SizedBox(height: tokens.space1),
                    Text(
                      l10n.engagementJourneyReplay,
                      style: text.bodySmall?.copyWith(color: SozPalette.muted),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
                SizedBox(height: tokens.space3),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const ValueKey('engagement-open-practice'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: level == null ? null : open,
                    child: Text(
                      restart
                          ? l10n.engagementRestartAction
                          : l10n.engagementOpenPractice,
                    ),
                  ),
                ),
                SizedBox(height: tokens.space2),
                Text(
                  l10n.engagementCoachSuggestion(
                    coachScenarioName(l10n, view.today.coachScenario),
                  ),
                  key: const ValueKey('engagement-coach-idea'),
                  style: text.bodyMedium?.copyWith(color: SozPalette.muted),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

bool _planNeedsAttention(EngagementView view) =>
    !view.today.doseMet ||
    view.showWelcome ||
    view.showReminderBanner ||
    view.streak.gentleRestart;

class _CollapsedPlan extends ConsumerWidget {
  const _CollapsedPlan({required this.attention});

  final bool attention;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final color = attention ? SozPalette.warning : SozPalette.violet;
    return Semantics(
      button: true,
      label: attention
          ? l10n.engagementPlanChipWarning
          : l10n.engagementTodayTitle,
      child: Material(
        key: const ValueKey('engagement-plan-chip'),
        color: attention ? SozPalette.warningSoft : SozPalette.card,
        elevation: 4,
        shadowColor: SozPalette.space.withValues(alpha: 0.28),
        shape: StadiumBorder(side: BorderSide(color: color, width: 1.5)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => ref
              .read(engagementControllerProvider.notifier)
              .setPlanCollapsed(false),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 14, 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    attention
                        ? Icons.notification_important_rounded
                        : Icons.today_rounded,
                    color: color,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.engagementPlanChip,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(color: SozPalette.ink),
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

class _ReminderNote extends ConsumerWidget {
  const _ReminderNote({required this.canStart, required this.onStart});

  final bool canStart;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return SozCard(
      key: const ValueKey('engagement-banner'),
      color: SozPalette.warningSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.engagementBannerHeading,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: tokens.space1),
          Text(l10n.engagementBannerBody),
          SizedBox(height: tokens.space2),
          Wrap(
            spacing: tokens.space2,
            runSpacing: tokens.space2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (canStart)
                FilledButton(
                  key: const ValueKey('engagement-banner-start'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: onStart,
                  child: Text(l10n.engagementBannerAction),
                ),
              TextButton(
                key: const ValueKey('engagement-banner-dismiss'),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: () => ref
                    .read(engagementControllerProvider.notifier)
                    .dismissReminderBanner(),
                child: Text(l10n.engagementBannerDismiss),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
