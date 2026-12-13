import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import '../../domain/breathing_schedule.dart';
import '../../domain/exercise_run.dart';
import '../widgets/playback_driver.dart';
import '../widgets/player_layout.dart';

/// Paced breathing with an orb that grows on the inhale and shrinks on the
/// exhale; the optional voicing sound is shown while exhaling.
class BreathingPlayer extends StatefulWidget {
  const BreathingPlayer({super.key, required this.run, required this.spec});

  final ExerciseRun run;
  final BreathingSpec spec;

  @override
  State<BreathingPlayer> createState() => _BreathingPlayerState();
}

class _BreathingPlayerState extends State<BreathingPlayer>
    with SingleTickerProviderStateMixin {
  late final BreathingController _controller = BreathingController(
    BreathingSchedule(widget.spec),
  );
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

  String _phaseLabel(AppLocalizations l10n, BreathPhase phase) =>
      switch (phase) {
        BreathPhase.inhale => l10n.practiceBreathInhale,
        BreathPhase.hold => l10n.practiceBreathHold,
        BreathPhase.exhale => l10n.practiceBreathExhale,
        BreathPhase.rest => l10n.practiceBreathRest,
      };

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
        final status = _controller.status;
        final moment = _controller.moment;
        final complete = status == BreathingStatus.complete;
        final running = status == BreathingStatus.running;
        final label = switch (status) {
          BreathingStatus.ready => l10n.practiceBreathReady,
          BreathingStatus.complete => l10n.practiceBreathDone,
          _ => _phaseLabel(l10n, moment.phase),
        };
        final voicing = widget.spec.voicing;
        final showVoicing =
            voicing != null &&
            !complete &&
            status != BreathingStatus.ready &&
            moment.phase == BreathPhase.exhale;
        return PlayerLayout(
          footer: ActionBar(
            children: [
              if (status == BreathingStatus.ready)
                FilledButton.icon(
                  key: const ValueKey('breathing-start'),
                  onPressed: _controller.start,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(l10n.commonStart),
                )
              else if (complete) ...[
                OutlinedButton.icon(
                  key: const ValueKey('breathing-again'),
                  onPressed: _controller.restart,
                  icon: const Icon(Icons.replay_rounded),
                  label: Text(l10n.practiceBreathAgain),
                ),
                FilledButton.icon(
                  key: const ValueKey('breathing-finish'),
                  onPressed: widget.run.finish,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(l10n.commonFinish),
                ),
              ] else
                FilledButton.icon(
                  key: const ValueKey('breathing-toggle'),
                  onPressed: running ? _controller.pause : _controller.resume,
                  icon: Icon(
                    running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  ),
                  label: Text(
                    running ? l10n.practicePause : l10n.practiceResume,
                  ),
                ),
            ],
          ),
          child: Column(
            children: [
              if (caution != null) ...[
                _CautionNote(text: context.localized(caution)),
                SizedBox(height: tokens.space3),
              ],
              SozPill(
                label: l10n.practiceBreathRound(
                  complete ? moment.rounds : moment.round,
                  moment.rounds,
                ),
                icon: Icons.autorenew_rounded,
                color: SozPalette.violetDark,
              ),
              SizedBox(height: tokens.space4),
              _BreathOrb(
                palette: palette,
                moment: moment,
                status: status,
                phaseLabel: label,
                reduceMotion: MediaQuery.disableAnimationsOf(context),
              ),
              SizedBox(height: tokens.space4),
              Semantics(
                liveRegion: true,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: text.headlineMedium,
                ),
              ),
              SizedBox(height: tokens.space2),
              SizedBox(
                height: 56,
                child: showVoicing
                    ? Semantics(
                        label: l10n.practiceBreathSay(
                          context.localized(voicing),
                        ),
                        excludeSemantics: true,
                        child: Text(
                          context.localized(voicing),
                          style: text.displaySmall?.copyWith(
                            color: palette.dark,
                            letterSpacing: 4,
                          ),
                        ),
                      )
                    : null,
              ),
              SizedBox(height: tokens.space3),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: _controller.overallProgress,
                  minHeight: 8,
                  semanticsLabel: l10n.practiceBreathRound(
                    moment.round,
                    moment.rounds,
                  ),
                ),
              ),
              SizedBox(height: tokens.space4),
              _PatternRow(spec: widget.spec, current: moment, active: running),
            ],
          ),
        );
      },
    );
  }
}

class _CautionNote extends StatelessWidget {
  const _CautionNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => SozCard(
    color: SozPalette.warningSoft,
    borderColor: SozPalette.warning,
    padding: EdgeInsets.all(context.tokens.space3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.health_and_safety_rounded, color: SozPalette.warning),
        SizedBox(width: context.tokens.space2),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

class _PatternRow extends StatelessWidget {
  const _PatternRow({
    required this.spec,
    required this.current,
    required this.active,
  });

  final BreathingSpec spec;
  final BreathMoment current;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = [
      (BreathPhase.inhale, spec.inhaleSeconds, l10n.practiceBreathInhale),
      (BreathPhase.hold, spec.holdSeconds, l10n.practiceBreathHold),
      (BreathPhase.exhale, spec.exhaleSeconds, l10n.practiceBreathExhale),
      (BreathPhase.rest, spec.restSeconds, l10n.practiceBreathRest),
    ];
    return Wrap(
      spacing: context.tokens.space2,
      runSpacing: context.tokens.space2,
      alignment: WrapAlignment.center,
      children: [
        for (final (phase, seconds, name) in entries)
          if (seconds > 0)
            SozPill(
              label: l10n.practiceBreathPatternItem(name, seconds),
              color: active && current.phase == phase
                  ? SozPalette.violetDark
                  : SozPalette.muted,
              background: active && current.phase == phase
                  ? SozPalette.violetSoft
                  : SozPalette.surface,
            ),
      ],
    );
  }
}

class _BreathOrb extends StatelessWidget {
  const _BreathOrb({
    required this.palette,
    required this.moment,
    required this.status,
    required this.phaseLabel,
    required this.reduceMotion,
  });

  static const _minScale = 0.42;

  final PlanetPalette palette;
  final BreathMoment moment;
  final BreathingStatus status;
  final String phaseLabel;
  final bool reduceMotion;

  double get _fill {
    if (status == BreathingStatus.ready || status == BreathingStatus.complete) {
      return status == BreathingStatus.complete ? 1 : 0;
    }
    if (!reduceMotion) return moment.lungFill;
    return switch (moment.phase) {
      BreathPhase.inhale || BreathPhase.hold => 1,
      BreathPhase.exhale || BreathPhase.rest => 0,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final size = (MediaQuery.sizeOf(context).width - 64).clamp(200.0, 300.0);
    final scale = _minScale + (1 - _minScale) * _fill;
    final showCount =
        status == BreathingStatus.running || status == BreathingStatus.paused;
    return Semantics(
      container: true,
      label: switch (status) {
        BreathingStatus.ready => phaseLabel,
        BreathingStatus.complete => phaseLabel,
        _ => l10n.practiceBreathAnnounce(phaseLabel, moment.secondsLeft),
      },
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              ProgressRing(
                value: showCount ? moment.progress : 0,
                size: size,
                stroke: 10,
                color: palette.base,
                track: palette.light.withValues(alpha: 0.35),
              ),
              Transform.scale(
                scale: scale,
                child: Container(
                  width: size - 36,
                  height: size - 36,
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
                        blurRadius: 32,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),
              if (status == BreathingStatus.complete)
                const Icon(Icons.check_rounded, size: 72, color: Colors.white)
              else if (showCount)
                Text(
                  '${moment.secondsLeft}',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: Colors.white,
                    fontSize: 56,
                    shadows: const [
                      Shadow(blurRadius: 8, color: Color(0x66000000)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
