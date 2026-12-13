import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import '../domain/exercise_run.dart';
import '../domain/level_preview.dart';
import '../domain/runner_flow.dart';
import 'players/self_rating_player.dart' show ratingColor;
import 'rating_labels.dart';
import 'widgets/player_layout.dart';

/// Result screen: XP earned, level progress and the self-rating summary,
/// with a retry when saving failed.
class RunnerCompletion extends StatelessWidget {
  const RunnerCompletion({
    super.key,
    required this.exercise,
    required this.level,
    required this.outcome,
    required this.saveStatus,
    required this.preview,
    required this.onRetry,
    required this.onContinue,
  });

  final JourneyExercise exercise;
  final JourneyLevel level;
  final ExerciseOutcome outcome;
  final SaveStatus saveStatus;
  final LevelPreview preview;
  final VoidCallback onRetry;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final palette =
        PlanetPalette.byName(level.planet.palette) ?? PlanetPalette.violet;
    final failed = saveStatus == SaveStatus.failed;
    final saved = saveStatus == SaveStatus.saved;
    final rating = outcome.selfRating;
    return PlayerLayout(
      footer: ActionBar(
        children: [
          if (failed)
            FilledButton.icon(
              key: const ValueKey('runner-retry'),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l10n.practiceRunnerRetrySave),
            )
          else
            FilledButton.icon(
              key: const ValueKey('runner-continue'),
              onPressed: saved ? onContinue : null,
              icon: saved
                  ? const Icon(Icons.arrow_forward_rounded)
                  : const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
              label: Text(l10n.commonContinue),
            ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(height: tokens.space3),
          _Burst(palette: palette),
          SizedBox(height: tokens.space3),
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              l10n.practiceRunnerCompleteTitle,
              textAlign: TextAlign.center,
              style: text.headlineMedium,
            ),
          ),
          SizedBox(height: tokens.space3),
          _XpCounter(xp: exercise.xp, palette: palette),
          SizedBox(height: tokens.space3),
          if (failed)
            Semantics(
              liveRegion: true,
              container: true,
              child: SozCard(
                key: const ValueKey('runner-save-error'),
                color: SozPalette.dangerSoft,
                borderColor: SozPalette.danger,
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: SozPalette.danger,
                    ),
                    SizedBox(width: tokens.space3),
                    Expanded(child: Text(l10n.practiceRunnerSaveFailed)),
                  ],
                ),
              ),
            )
          else
            Semantics(
              liveRegion: true,
              child: Text(
                saved ? l10n.practiceRunnerSaved : l10n.practiceRunnerSaving,
                style: text.bodyMedium?.copyWith(color: SozPalette.muted),
              ),
            ),
          SizedBox(height: tokens.space4),
          SozCard(
            child: Row(
              children: [
                ProgressRing(
                  value: preview.ratio,
                  size: 72,
                  stroke: 9,
                  color: palette.base,
                  track: palette.light.withValues(alpha: 0.4),
                  child: Text(
                    '${preview.done}/${preview.total}',
                    style: text.labelLarge,
                  ),
                ),
                SizedBox(width: tokens.space4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        preview.isComplete
                            ? l10n.practiceRunnerLevelComplete
                            : l10n.practiceRunnerLevelProgress(
                                preview.done,
                                preview.total,
                              ),
                        style: text.titleSmall,
                      ),
                      SizedBox(height: tokens.space1),
                      if (preview.isComplete)
                        StarRow(stars: preview.stars, size: 28)
                      else
                        Text(
                          l10n.practiceRunnerLevelHint,
                          style: text.bodySmall?.copyWith(
                            color: SozPalette.muted,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (rating != null) ...[
            SizedBox(height: tokens.space3),
            SozCard(
              key: const ValueKey('runner-rating-summary'),
              color: ratingColor(rating).withValues(alpha: 0.18),
              borderColor: ratingColor(rating),
              child: Row(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: ratingColor(rating),
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(
                      dimension: 48,
                      child: Center(
                        child: Text(
                          '$rating',
                          style: text.titleLarge?.copyWith(
                            color: SozPalette.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: tokens.space3),
                  Expanded(
                    child: Text(
                      l10n.practiceRunnerRatingSummary(
                        rating,
                        SelfRatingSpec.maxScore,
                        ratingLabel(l10n, rating),
                      ),
                      style: text.titleSmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Burst extends StatelessWidget {
  const _Burst({required this.palette});

  final PlanetPalette palette;

  @override
  Widget build(BuildContext context) {
    final duration = context.tokens.motion(
      context,
      const Duration(milliseconds: 700),
    );
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: duration == Duration.zero ? 1 : 0, end: 1),
        duration: duration,
        curve: Curves.elasticOut,
        builder: (context, value, _) => Transform.scale(
          scale: value.clamp(0.0, 1.4),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                center: const Alignment(-0.3, -0.35),
                colors: [palette.light, palette.base, palette.dark],
                stops: const [0, 0.55, 1],
              ),
              boxShadow: [
                BoxShadow(
                  color: palette.base.withValues(alpha: 0.45),
                  blurRadius: 28,
                ),
              ],
            ),
            child: const SizedBox.square(
              dimension: 96,
              child: Icon(Icons.check_rounded, size: 60, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

class _XpCounter extends StatelessWidget {
  const _XpCounter({required this.xp, required this.palette});

  final int xp;
  final PlanetPalette palette;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final duration = context.tokens.motion(
      context,
      const Duration(milliseconds: 900),
    );
    return Semantics(
      label: l10n.practiceRunnerXpEarned(xp),
      excludeSemantics: true,
      child: TweenAnimationBuilder<int>(
        tween: IntTween(begin: duration == Duration.zero ? xp : 0, end: xp),
        duration: duration,
        curve: Curves.easeOutCubic,
        builder: (context, value, _) => DecoratedBox(
          decoration: BoxDecoration(
            color: SozPalette.sun,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.bolt_rounded, color: SozPalette.ink),
                const SizedBox(width: 4),
                Text(
                  l10n.practiceRunnerXpGain(value),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: SozPalette.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
