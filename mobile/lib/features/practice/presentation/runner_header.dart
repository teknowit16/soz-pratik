import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import '../domain/runner_flow.dart';

/// Planet-coloured top bar of the runner: close button, titles and the
/// intro → exercise → result progress.
class RunnerHeader extends StatelessWidget {
  const RunnerHeader({
    super.key,
    required this.exercise,
    required this.level,
    required this.phase,
    required this.onClose,
  });

  final JourneyExercise exercise;
  final JourneyLevel level;
  final RunnerPhase phase;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final palette =
        PlanetPalette.byName(level.planet.palette) ?? PlanetPalette.violet;
    final onColor = palette.base.computeLuminance() > 0.35
        ? SozPalette.ink
        : Colors.white;
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: palette.gradient,
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(tokens.radiusLg),
          ),
          boxShadow: tokens.cardShadow,
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              tokens.space2,
              tokens.space2,
              tokens.space4,
              tokens.space3,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      key: const ValueKey('runner-close'),
                      tooltip: l10n.commonClose,
                      onPressed: onClose,
                      color: onColor,
                      icon: const Icon(Icons.close_rounded),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${l10n.commonLevelNumber(level.number)} · '
                            '${context.localized(level.title)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.labelLarge?.copyWith(
                              color: onColor.withValues(alpha: 0.85),
                            ),
                          ),
                          Semantics(
                            header: true,
                            child: Text(
                              context.localized(exercise.title),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: text.titleLarge?.copyWith(
                                color: onColor,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: tokens.space2),
                Padding(
                  padding: EdgeInsets.only(left: tokens.space2),
                  child: _PhaseSteps(phase: phase, color: onColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhaseSteps extends StatelessWidget {
  const _PhaseSteps({required this.phase, required this.color});

  final RunnerPhase phase;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labels = [
      l10n.practiceRunnerPhaseIntro,
      l10n.practiceRunnerPhasePlay,
      l10n.practiceRunnerPhaseDone,
    ];
    final duration = context.tokens.motion(
      context,
      context.tokens.motionMedium,
    );
    return Semantics(
      label: l10n.practiceRunnerPhaseAnnounce(
        phase.index + 1,
        labels.length,
        labels[phase.index],
      ),
      excludeSemantics: true,
      child: Row(
        children: [
          for (final (i, label) in labels.indexed)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedContainer(
                      duration: duration,
                      height: 6,
                      decoration: BoxDecoration(
                        color: color.withValues(
                          alpha: i <= phase.index ? 0.95 : 0.3,
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: color.withValues(
                          alpha: i == phase.index ? 1 : 0.75,
                        ),
                        fontWeight: i == phase.index
                            ? FontWeight.w900
                            : FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
