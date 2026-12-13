import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/progress/progress.dart';

import '../../domain/journey_models.dart';
import '../../domain/journey_progress.dart';
import '../journey_labels.dart';
import '../planets/planet_sphere.dart';
import 'level_plan.dart';

/// Opens the level sheet and returns the exercise the learner chose to start,
/// or `null` when the sheet was dismissed.
Future<JourneyExercise?> showLevelSheet(
  BuildContext context, {
  required LevelProgress progress,
}) => showModalBottomSheet<JourneyExercise>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: const BoxConstraints(maxWidth: 560),
  builder: (context) => LevelSheet(progress: progress),
);

class LevelSheet extends ConsumerWidget {
  const LevelSheet({super.key, required this.progress});

  final LevelProgress progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final level = progress.level;
    final counts =
        ref.watch(progressProvider).value?.exerciseCounts ?? const {};
    final locked = progress.status == LevelStatus.locked;
    final plan = LevelPlan.of(progress, counts);
    final palette =
        PlanetPalette.byName(level.planet.palette) ?? PlanetPalette.violet;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        tokens.space5,
        tokens.space1,
        tokens.space5,
        tokens.space5,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox.square(
                dimension: 84,
                child: PlanetSphere(
                  look: level.planet,
                  size: 84,
                  locked: locked,
                  variant: level.number,
                ),
              ),
              SizedBox(width: tokens.space4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SozPill(
                      label: l10n.commonLevelNumber(level.number),
                      icon: locked ? Icons.lock_rounded : Icons.public_rounded,
                      color: palette.dark,
                    ),
                    SizedBox(height: tokens.space2),
                    Semantics(
                      header: true,
                      child: Text(
                        context.localized(level.title),
                        style: textTheme.headlineSmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.space3),
          Text(
            context.localized(level.summary),
            style: textTheme.bodyLarge?.copyWith(color: SozPalette.muted),
          ),
          SizedBox(height: tokens.space4),
          Wrap(
            spacing: tokens.space2,
            runSpacing: tokens.space2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SozPill(
                label: l10n.commonMinutes(level.minutes),
                icon: Icons.schedule_rounded,
                color: SozPalette.violetDark,
              ),
              SozPill(
                label: l10n.commonXp(level.xp),
                icon: Icons.bolt_rounded,
                color: SozPalette.warning,
              ),
              if (!locked) StarRow(stars: progress.stars, size: 24),
            ],
          ),
          SizedBox(height: tokens.space5),
          if (locked)
            _LockedNotice(unlockLevel: level.number - 1)
          else ...[
            SectionHeader(
              title: l10n.journeySheetExercises,
              trailing: Text(
                l10n.journeySheetProgress(
                  progress.completedExercises,
                  progress.totalExercises,
                ),
                style: textTheme.labelLarge?.copyWith(color: SozPalette.muted),
              ),
            ),
            for (final exercise in level.exercises)
              _ExerciseRow(
                exercise: exercise,
                completions: counts[exercise.id] ?? 0,
                highlighted:
                    plan?.exercise.id == exercise.id &&
                    plan?.action != LevelAction.replay,
                onTap: () => Navigator.of(context).pop(exercise),
              ),
            SizedBox(height: tokens.space3),
            if (progress.status == LevelStatus.completed)
              Padding(
                padding: EdgeInsets.only(bottom: tokens.space3),
                child: Text(
                  progress.stars >= journeyMaxStars
                      ? l10n.journeySheetAllStars
                      : l10n.journeySheetReplayHint(journeyMaxStars),
                  style: textTheme.bodyMedium?.copyWith(
                    color: SozPalette.muted,
                  ),
                ),
              ),
            if (plan != null) ...[
              if (plan.action != LevelAction.replay)
                Padding(
                  padding: EdgeInsets.only(bottom: tokens.space2),
                  child: Text(
                    l10n.journeySheetNextUp(
                      context.localized(plan.exercise.title),
                    ),
                    style: textTheme.bodySmall?.copyWith(
                      color: SozPalette.muted,
                    ),
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const ValueKey('level-sheet-cta'),
                  onPressed: () => Navigator.of(context).pop(plan.exercise),
                  icon: const Icon(Icons.rocket_launch_rounded),
                  label: Text(switch (plan.action) {
                    LevelAction.start => l10n.journeySheetStartLevel,
                    LevelAction.continueLevel => l10n.journeySheetStartNext,
                    LevelAction.replay => l10n.journeySheetReplay,
                  }),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _LockedNotice extends StatelessWidget {
  const _LockedNotice({required this.unlockLevel});

  final int unlockLevel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SozPalette.violetSoft,
        borderRadius: BorderRadius.circular(tokens.radiusMd),
      ),
      child: Padding(
        padding: EdgeInsets.all(tokens.space4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.lock_rounded, color: SozPalette.violetDark),
            SizedBox(width: tokens.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.journeySheetLockedTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(l10n.journeySheetLockedBody(unlockLevel)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow({
    required this.exercise,
    required this.completions,
    required this.highlighted,
    required this.onTap,
  });

  final JourneyExercise exercise;
  final int completions;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final style = kindStyle(exercise.kind);
    final done = completions > 0;
    final title = context.localized(exercise.title);
    final kind = kindLabel(l10n, exercise.kind);
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.space2),
      child: Semantics(
        button: true,
        label: l10n.journeyExerciseSemantics(
          title,
          kind,
          exercise.minutes,
          exercise.xp,
          done
              ? l10n.journeyExerciseDone(completions)
              : l10n.journeyExerciseTodo,
        ),
        excludeSemantics: true,
        onTap: onTap,
        child: Material(
          color: highlighted ? SozPalette.violetSoft : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.radiusMd),
            side: BorderSide(
              color: highlighted ? SozPalette.violet : SozPalette.line,
              width: highlighted ? 1.5 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: tokens.space3,
                  vertical: tokens.space2,
                ),
                child: Row(
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: style.background,
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox.square(
                        dimension: 40,
                        child: Icon(
                          style.icon,
                          color: style.foreground,
                          size: 22,
                        ),
                      ),
                    ),
                    SizedBox(width: tokens.space3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$kind · ${l10n.commonMinutes(exercise.minutes)} · '
                            '${l10n.commonXp(exercise.xp)}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: SozPalette.muted),
                          ),
                        ],
                      ),
                    ),
                    if (done) ...[
                      SizedBox(width: tokens.space2),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            color: SozPalette.success,
                            size: 24,
                          ),
                          Text(
                            l10n.journeySheetDoneCount(completions),
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: SozPalette.success,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
