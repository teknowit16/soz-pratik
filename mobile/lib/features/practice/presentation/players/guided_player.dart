import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import '../../domain/exercise_run.dart';
import '../../domain/guided_session.dart';
import '../widgets/playback_driver.dart';
import '../widgets/player_layout.dart';

/// Timed, narrated steps that advance on their own with a countdown ring.
class GuidedPlayer extends StatefulWidget {
  const GuidedPlayer({super.key, required this.run, required this.spec});

  final ExerciseRun run;
  final GuidedSpec spec;

  @override
  State<GuidedPlayer> createState() => _GuidedPlayerState();
}

class _GuidedPlayerState extends State<GuidedPlayer>
    with SingleTickerProviderStateMixin {
  late final GuidedController _controller = GuidedController(widget.spec);
  late final PlaybackDriver _driver;

  @override
  void initState() {
    super.initState();
    _driver = PlaybackDriver(vsync: this, controller: _controller);
  }

  @override
  void dispose() {
    _driver.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final palette =
        PlanetPalette.byName(widget.run.level.planet.palette) ??
        PlanetPalette.violet;
    final caution = widget.run.exercise.caution;
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final c = _controller;
        final complete = c.isComplete;
        final paused = c.status == GuidedStatus.paused;
        final step = widget.spec.steps[c.index];
        return PlayerLayout(
          footer: ActionBar(
            children: [
              IconButton.outlined(
                key: const ValueKey('guided-back'),
                tooltip: l10n.commonBack,
                onPressed: c.back,
                icon: const Icon(Icons.skip_previous_rounded),
              ),
              if (complete)
                FilledButton.icon(
                  key: const ValueKey('guided-finish'),
                  onPressed: widget.run.finish,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(l10n.commonFinish),
                )
              else
                FilledButton.icon(
                  key: const ValueKey('guided-toggle'),
                  onPressed: c.togglePause,
                  icon: Icon(
                    paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                  ),
                  label: Text(
                    paused ? l10n.practiceResume : l10n.practicePause,
                  ),
                ),
              IconButton.outlined(
                key: const ValueKey('guided-skip'),
                tooltip: l10n.commonSkip,
                onPressed: complete ? null : c.skip,
                icon: const Icon(Icons.skip_next_rounded),
              ),
            ],
          ),
          child: Column(
            children: [
              if (caution != null) ...[
                SozCard(
                  color: SozPalette.warningSoft,
                  borderColor: SozPalette.warning,
                  padding: EdgeInsets.all(tokens.space3),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.health_and_safety_rounded,
                        color: SozPalette.warning,
                      ),
                      SizedBox(width: tokens.space2),
                      Expanded(child: Text(context.localized(caution))),
                    ],
                  ),
                ),
                SizedBox(height: tokens.space3),
              ],
              _StepDots(count: c.stepCount, current: c.index, done: complete),
              SizedBox(height: tokens.space3),
              SozPill(
                label: complete
                    ? l10n.practiceGuidedDone
                    : l10n.practiceGuidedStep(c.index + 1, c.stepCount),
                icon: complete
                    ? Icons.check_circle_rounded
                    : Icons.self_improvement_rounded,
                color: SozPalette.violetDark,
              ),
              SizedBox(height: tokens.space5),
              Semantics(
                label: complete
                    ? l10n.practiceGuidedDone
                    : l10n.practiceBreathAnnounce(
                        l10n.practiceGuidedStep(c.index + 1, c.stepCount),
                        c.secondsLeft,
                      ),
                container: true,
                child: ExcludeSemantics(
                  child: ProgressRing(
                    value: complete ? 1 : c.stepProgress,
                    size: 148,
                    stroke: 12,
                    color: palette.base,
                    track: palette.light.withValues(alpha: 0.4),
                    child: complete
                        ? Icon(
                            Icons.check_rounded,
                            size: 64,
                            color: palette.dark,
                          )
                        : Text(
                            '${c.secondsLeft}',
                            style: text.displaySmall?.copyWith(
                              color: palette.dark,
                              fontSize: 48,
                            ),
                          ),
                  ),
                ),
              ),
              SizedBox(height: tokens.space5),
              AnimatedSwitcher(
                duration: tokens.motion(context, tokens.motionMedium),
                child: Semantics(
                  key: ValueKey(c.index),
                  liveRegion: true,
                  child: Text(
                    context.localized(step.text),
                    textAlign: TextAlign.center,
                    style: text.headlineSmall?.copyWith(fontSize: 26),
                  ),
                ),
              ),
              SizedBox(height: tokens.space4),
              if (paused)
                SozPill(
                  label: l10n.practicePaused,
                  icon: Icons.pause_circle_rounded,
                  color: SozPalette.warning,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots({
    required this.count,
    required this.current,
    required this.done,
  });

  final int count;
  final int current;
  final bool done;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      children: [
        for (var i = 0; i < count; i++)
          Expanded(
            child: Container(
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: done || i < current
                    ? SozPalette.mint
                    : i == current
                    ? SozPalette.violet
                    : SozPalette.line,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
      ],
    ),
  );
}
