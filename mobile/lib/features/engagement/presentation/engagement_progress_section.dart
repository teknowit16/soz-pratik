import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';

import '../application/engagement_controller.dart';
import '../domain/achievements.dart';
import '../domain/engagement_view.dart';
import 'engagement_labels.dart';
import 'rank_line.dart';

/// Rank, weekly recap and badges for the progress tab.
class EngagementProgressSection extends ConsumerWidget {
  const EngagementProgressSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(engagementControllerProvider);
    final tokens = context.tokens;
    return switch (state) {
      AsyncData(:final value) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _RankCard(view: value),
          SizedBox(height: tokens.space4),
          _RecapCard(view: value),
          SizedBox(height: tokens.space4),
          _Badges(view: value),
          SizedBox(height: tokens.space4),
        ],
      ),
      AsyncError() => Padding(
        padding: EdgeInsets.only(bottom: tokens.space4),
        child: SozCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.engagementPlanError),
              TextButton(
                onPressed: () => ref.invalidate(engagementControllerProvider),
                child: Text(context.l10n.engagementPlanRetry),
              ),
            ],
          ),
        ),
      ),
      _ => Padding(
        padding: EdgeInsets.only(bottom: tokens.space4),
        child: const SozCard(
          child: Row(
            children: [
              SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ],
          ),
        ),
      ),
    };
  }
}

class _RankCard extends StatelessWidget {
  const _RankCard({required this.view});

  final EngagementView view;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return SozCard(
      key: const ValueKey('engagement-rank'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.engagementRankHeading,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: tokens.space2),
          RankCaption(rank: view.rank, onDark: false),
          SizedBox(height: tokens.space3),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: view.rank.fraction,
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecapCard extends StatelessWidget {
  const _RecapCard({required this.view});

  final EngagementView view;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final recap = view.recap;
    final levels = recap.levelsFinished;
    return SozCard(
      key: const ValueKey('engagement-recap'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.engagementRecapHeading,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: tokens.space2),
          Wrap(
            spacing: tokens.space2,
            runSpacing: tokens.space2,
            children: [
              SozPill(
                icon: Icons.timer_rounded,
                label: l10n.engagementRecapMinutes(recap.minutes),
                color: SozPalette.violetDark,
              ),
              SozPill(
                icon: Icons.calendar_today_rounded,
                label: l10n.engagementRecapDays(recap.activeDays),
                color: SozPalette.teal,
              ),
              SozPill(
                icon: Icons.task_alt_rounded,
                label: l10n.engagementRecapExercises(recap.exercisesCompleted),
                color: SozPalette.coral,
              ),
              if (levels != null)
                SozPill(
                  icon: Icons.public_rounded,
                  label: l10n.engagementRecapLevels(levels),
                  color: SozPalette.sky,
                ),
            ],
          ),
          SizedBox(height: tokens.space3),
          Text(
            recapSuggestionText(l10n, recap.suggestion),
            key: const ValueKey('engagement-recap-suggestion'),
          ),
        ],
      ),
    );
  }
}

class _Badges extends StatelessWidget {
  const _Badges({required this.view});

  final EngagementView view;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final unlocked = view.unlocked.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: l10n.engagementBadgeHeading,
          trailing: Text(
            l10n.engagementBadgeProgress(unlocked, AchievementId.values.length),
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: SozPalette.muted),
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 520 ? 3 : 2;
            final width =
                (constraints.maxWidth - (columns - 1) * tokens.space2) /
                columns;
            return Wrap(
              spacing: tokens.space2,
              runSpacing: tokens.space2,
              children: [
                for (final id in AchievementId.values)
                  SizedBox(
                    width: width,
                    child: _BadgeTile(
                      id: id,
                      unlocked: view.unlocked.contains(id),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({required this.id, required this.unlocked});

  final AchievementId id;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final title = achievementTitle(l10n, id);
    final body = achievementBody(l10n, id);
    final color = unlocked ? achievementColor(id) : SozPalette.muted;
    return Semantics(
      key: ValueKey('engagement-badge-${id.name}'),
      button: true,
      label: unlocked
          ? l10n.engagementBadgeUnlocked(title, body)
          : l10n.engagementBadgeLocked(title, body),
      excludeSemantics: true,
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusMd),
          side: BorderSide(
            color: unlocked ? color.withValues(alpha: 0.45) : SozPalette.line,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(title),
              content: Text(body),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(context.l10n.commonClose),
                ),
              ],
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: EdgeInsets.all(tokens.space3),
              child: Row(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: unlocked ? 0.16 : 0.08),
                      shape: BoxShape.circle,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        unlocked ? achievementIcon(id) : Icons.lock_rounded,
                        color: color,
                        size: 22,
                      ),
                    ),
                  ),
                  SizedBox(width: tokens.space2),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: unlocked ? SozPalette.ink : SozPalette.muted,
                      ),
                    ),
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
