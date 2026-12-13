import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import '../../domain/exercise_run.dart';
import '../../domain/phrasing_session.dart';
import '../widgets/playback_driver.dart';
import '../widgets/player_layout.dart';

/// Reads a text phrase by phrase with a visible pause bar between phrases,
/// then lets the reader practise freely at their own pace.
class PhrasingPlayer extends StatefulWidget {
  const PhrasingPlayer({super.key, required this.run, required this.spec});

  final ExerciseRun run;
  final PhrasingSpec spec;

  @override
  State<PhrasingPlayer> createState() => _PhrasingPlayerState();
}

class _PhrasingPlayerState extends State<PhrasingPlayer>
    with SingleTickerProviderStateMixin {
  late final PhrasingController _controller;
  late final PlaybackDriver _driver;
  bool _initialised = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _initialised = true;
    _controller = PhrasingController(
      phrases: phrasesOf(context.localized(widget.spec.text)),
      pauseMs: widget.spec.pauseMs,
    );
    _driver = PlaybackDriver(vsync: this, controller: _controller);
  }

  @override
  void dispose() {
    if (_initialised) {
      _driver.dispose();
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final palette =
        PlanetPalette.byName(widget.run.level.planet.palette) ??
        PlanetPalette.violet;
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final c = _controller;
        final free = c.mode == PhrasingMode.free;
        final status = c.status;
        final playing = status == PhrasingStatus.playing;
        final moment = free || status == PhrasingStatus.ready ? null : c.moment;
        final inPause = moment != null && moment.isPause && !moment.isComplete;
        return PlayerLayout(
          footer: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ActionBar(
                children: [
                  if (free) ...[
                    IconButton.outlined(
                      key: const ValueKey('phrasing-prev'),
                      tooltip: l10n.practicePhrasingPrevious,
                      onPressed: c.freePhrase == 0 ? null : c.previousPhrase,
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    FilledButton.icon(
                      key: const ValueKey('phrasing-next'),
                      onPressed: c.nextPhrase,
                      icon: const Icon(Icons.chevron_right_rounded),
                      label: Text(l10n.practicePhrasingNextPhrase),
                    ),
                    OutlinedButton(
                      key: const ValueKey('phrasing-guided'),
                      onPressed: c.backToGuided,
                      child: Text(l10n.practicePhrasingBackToGuided),
                    ),
                  ] else ...[
                    FilledButton.icon(
                      key: const ValueKey('phrasing-toggle'),
                      onPressed: c.togglePlay,
                      icon: Icon(
                        playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                      label: Text(
                        playing
                            ? l10n.practicePause
                            : status == PhrasingStatus.paused
                            ? l10n.practiceResume
                            : status == PhrasingStatus.complete
                            ? l10n.practicePhrasingAgain
                            : l10n.commonStart,
                      ),
                    ),
                    if (status == PhrasingStatus.paused ||
                        status == PhrasingStatus.complete)
                      OutlinedButton.icon(
                        key: const ValueKey('phrasing-restart'),
                        onPressed: c.restart,
                        icon: const Icon(Icons.replay_rounded),
                        label: Text(l10n.practicePhrasingRestart),
                      ),
                  ],
                ],
              ),
              SizedBox(height: tokens.space2),
              Wrap(
                spacing: tokens.space2,
                runSpacing: tokens.space2,
                alignment: WrapAlignment.center,
                children: [
                  if (c.canPractiseFreely && !free)
                    OutlinedButton.icon(
                      key: const ValueKey('phrasing-free'),
                      onPressed: c.practiseFreely,
                      icon: const Icon(Icons.self_improvement_rounded),
                      label: Text(l10n.practicePhrasingFree),
                    ),
                  FilledButton.tonalIcon(
                    key: const ValueKey('phrasing-finish'),
                    onPressed: c.canPractiseFreely ? widget.run.finish : null,
                    icon: const Icon(Icons.check_rounded),
                    label: Text(l10n.commonFinish),
                  ),
                ],
              ),
            ],
          ),
          child: Column(
            children: [
              Wrap(
                spacing: tokens.space2,
                runSpacing: tokens.space2,
                alignment: WrapAlignment.center,
                children: [
                  SozPill(
                    label: l10n.practicePhrasingPause(widget.spec.pauseMs),
                    icon: Icons.pause_circle_outline_rounded,
                    color: SozPalette.violetDark,
                  ),
                  SozPill(
                    label: free
                        ? l10n.practicePhrasingModeFree
                        : l10n.practicePhrasingModeGuided,
                    icon: free
                        ? Icons.self_improvement_rounded
                        : Icons.smart_display_rounded,
                    color: palette.dark,
                  ),
                ],
              ),
              SizedBox(height: tokens.space4),
              _PhraseFlow(controller: c, palette: palette),
              SizedBox(height: tokens.space4),
              _PauseBar(
                visible: !free,
                inPause: inPause,
                progress: inPause ? moment.progress : 0,
                palette: palette,
              ),
              SizedBox(height: tokens.space3),
              Semantics(
                liveRegion: true,
                child: Text(
                  _statusText(l10n, c, inPause),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(color: SozPalette.muted),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _statusText(AppLocalizations l10n, PhrasingController c, bool pause) {
    if (c.mode == PhrasingMode.free) return l10n.practicePhrasingFreeHint;
    return switch (c.status) {
      PhrasingStatus.ready => l10n.practicePhrasingReady,
      PhrasingStatus.paused => l10n.practicePaused,
      PhrasingStatus.complete => l10n.practicePhrasingComplete,
      PhrasingStatus.playing =>
        pause
            ? l10n.practicePhrasingPauseNow
            : l10n.practicePhrasingReadNow(
                (c.activePhrase ?? 0) + 1,
                c.phrases.length,
              ),
    };
  }
}

class _PhraseFlow extends StatelessWidget {
  const _PhraseFlow({required this.controller, required this.palette});

  final PhrasingController controller;
  final PlanetPalette palette;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final active = controller.activePhrase;
    final reading =
        controller.mode == PhrasingMode.free ||
        (controller.status != PhrasingStatus.ready &&
            !controller.moment.isPause);
    final style = Theme.of(context).textTheme.headlineSmall
        ?.copyWith(fontSize: 26, height: 1.4);
    final duration = tokens.motion(context, tokens.motionFast);
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: tokens.space2,
      runSpacing: tokens.space3,
      children: [
        for (final (i, phrase) in controller.phrases.indexed) ...[
          if (i > 0)
            const ExcludeSemantics(
              child: Icon(
                Icons.more_vert_rounded,
                size: 22,
                color: SozPalette.muted,
              ),
            ),
          Semantics(
            selected: i == active,
            child: AnimatedContainer(
              duration: duration,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: i == active && reading
                    ? palette.light.withValues(alpha: 0.6)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: i == active
                      ? (reading ? palette.base : palette.light)
                      : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Text(
                phrase,
                style: style?.copyWith(
                  color: i == active ? SozPalette.ink : SozPalette.muted,
                  fontWeight: i == active ? FontWeight.w900 : FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _PauseBar extends StatelessWidget {
  const _PauseBar({
    required this.visible,
    required this.inPause,
    required this.progress,
    required this.palette,
  });

  final bool visible;
  final bool inPause;
  final double progress;
  final PlanetPalette palette;

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox(height: 40);
    final l10n = context.l10n;
    return Semantics(
      label: l10n.practicePhrasingPauseBar,
      value: inPause ? '${(progress * 100).round()}%' : null,
      child: ExcludeSemantics(
        child: Row(
          children: [
            Icon(
              Icons.pause_rounded,
              color: inPause ? palette.dark : SozPalette.line,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: inPause ? progress : 0,
                  minHeight: 16,
                  color: palette.base,
                  backgroundColor: palette.light.withValues(alpha: 0.35),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
