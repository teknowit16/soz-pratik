import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import '../../domain/exercise_run.dart';
import '../../domain/pacing_session.dart';
import '../widgets/playback_driver.dart';
import '../widgets/player_layout.dart';

/// Syllable-paced speech: a filling bar under each syllable (stretch) or a
/// visual metronome pulse (beat), both at the exercise's syllables/minute.
class PacingPlayer extends StatefulWidget {
  const PacingPlayer({super.key, required this.run, required this.spec});

  final ExerciseRun run;
  final PacingSpec spec;

  @override
  State<PacingPlayer> createState() => _PacingPlayerState();
}

class _PacingPlayerState extends State<PacingPlayer>
    with SingleTickerProviderStateMixin {
  late final PacingController _controller;
  late final PlaybackDriver _driver;
  int _lastBeat = 0;
  bool _initialised = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _initialised = true;
    _controller = PacingController(
      spec: widget.spec,
      items: [for (final item in widget.spec.items) context.localized(item)],
    );
    _driver = PlaybackDriver(vsync: this, controller: _controller);
    _controller.addListener(_haptic);
  }

  @override
  void dispose() {
    if (_initialised) {
      _controller.removeListener(_haptic);
      _driver.dispose();
      _controller.dispose();
    }
    super.dispose();
  }

  void _haptic() {
    final beat = _controller.beatCount;
    if (beat == _lastBeat) return;
    _lastBeat = beat;
    if (widget.spec.style == PacingStyle.beat && _controller.isPlaying) {
      unawaited(HapticFeedback.selectionClick().onError((_, _) {}));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final palette =
        PlanetPalette.byName(widget.run.level.planet.palette) ??
        PlanetPalette.violet;
    final isBeat = widget.spec.style == PacingStyle.beat;
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final c = _controller;
        final status = c.status;
        final active =
            status == PacingStatus.playing || status == PacingStatus.countIn;
        final canFinish = c.allItemsDone;
        return PlayerLayout(
          footer: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ActionBar(
                children: [
                  IconButton.outlined(
                    key: const ValueKey('pacing-prev'),
                    tooltip: l10n.practicePacingPreviousItem,
                    onPressed: c.itemIndex == 0 ? null : c.previousItem,
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  FilledButton.icon(
                    key: const ValueKey('pacing-toggle'),
                    onPressed: c.togglePlay,
                    icon: Icon(
                      active ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    ),
                    label: Text(
                      active
                          ? l10n.practicePause
                          : status == PacingStatus.itemDone
                          ? l10n.practicePacingAgain
                          : l10n.commonStart,
                    ),
                  ),
                  IconButton.outlined(
                    key: const ValueKey('pacing-next'),
                    tooltip: l10n.practicePacingNextItem,
                    onPressed: c.isLastItem ? null : c.nextItem,
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              SizedBox(height: tokens.space2),
              FilledButton.tonalIcon(
                key: const ValueKey('pacing-finish'),
                onPressed: canFinish ? widget.run.finish : null,
                icon: const Icon(Icons.check_rounded),
                label: Text(
                  canFinish
                      ? l10n.commonFinish
                      : l10n.practicePacingProgress(
                          c.completedItems.length,
                          c.items.length,
                        ),
                ),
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
                    label: l10n.practicePacingTempo(
                      widget.spec.syllablesPerMinute,
                    ),
                    icon: Icons.speed_rounded,
                    color: SozPalette.violetDark,
                  ),
                  SozPill(
                    label: isBeat
                        ? l10n.practicePacingStyleBeat
                        : l10n.practicePacingStyleStretch,
                    icon: isBeat
                        ? Icons.graphic_eq_rounded
                        : Icons.linear_scale_rounded,
                    color: palette.dark,
                  ),
                  SozPill(
                    label: l10n.practicePacingItemPosition(
                      c.itemIndex + 1,
                      c.items.length,
                    ),
                    icon: c.completedItems.contains(c.itemIndex)
                        ? Icons.check_circle_rounded
                        : Icons.format_list_numbered_rounded,
                    color: SozPalette.muted,
                  ),
                ],
              ),
              SizedBox(height: tokens.space4),
              if (isBeat) ...[
                _MetronomePulse(controller: c, palette: palette),
                SizedBox(height: tokens.space4),
              ] else
                _CountIn(controller: c, palette: palette),
              Semantics(
                container: true,
                label: l10n.practicePacingItemLabel(c.item.plainText),
                child: _SyllableBoard(
                  controller: c,
                  palette: palette,
                  showBars: !isBeat,
                ),
              ),
              SizedBox(height: tokens.space4),
              Semantics(
                liveRegion: true,
                child: Text(
                  switch (status) {
                    PacingStatus.ready => l10n.practicePacingReady,
                    PacingStatus.countIn => l10n.practicePacingGetReady,
                    PacingStatus.playing =>
                      isBeat
                          ? l10n.practicePacingSpeakOnBeat
                          : l10n.practicePacingSpeakWithBar,
                    PacingStatus.paused => l10n.practicePaused,
                    PacingStatus.itemDone => l10n.practicePacingItemDone,
                  },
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
}

class _CountIn extends StatelessWidget {
  const _CountIn({required this.controller, required this.palette});

  final PacingController controller;
  final PlanetPalette palette;

  @override
  Widget build(BuildContext context) {
    final left = controller.countInLeft;
    final show = controller.status == PacingStatus.countIn && left > 0;
    return SizedBox(
      height: 72,
      child: Center(
        child: show
            ? ExcludeSemantics(
                child: Text(
                  '$left',
                  style: Theme.of(context).textTheme.displaySmall
                      ?.copyWith(color: palette.dark, fontSize: 52),
                ),
              )
            : null,
      ),
    );
  }
}

class _MetronomePulse extends StatelessWidget {
  const _MetronomePulse({required this.controller, required this.palette});

  final PacingController controller;
  final PlanetPalette palette;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final running =
        controller.status == PacingStatus.playing ||
        controller.status == PacingStatus.countIn;
    final p = controller.beatProgress;
    // Sharp attack on the beat, smooth decay until the next one.
    final pulse = running ? (1 - p) * (1 - p) : 0.0;
    final scale = reduce ? 1.0 : 1 + 0.28 * pulse;
    final lit = running && (reduce ? p < 0.3 : true);
    final left = controller.countInLeft;
    return ExcludeSemantics(
      child: SizedBox(
        height: 150,
        child: Center(
          child: Transform.scale(
            scale: scale,
            child: Container(
              width: 112,
              height: 112,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-0.3, -0.35),
                  colors: [palette.light, palette.base, palette.dark],
                  stops: const [0, 0.55, 1],
                ),
                boxShadow: [
                  BoxShadow(
                    color: palette.base.withValues(
                      alpha: lit ? 0.25 + 0.4 * pulse : 0.15,
                    ),
                    blurRadius: 12 + 30 * pulse,
                    spreadRadius: 2 + 6 * pulse,
                  ),
                ],
              ),
              child: controller.status == PacingStatus.countIn && left > 0
                  ? Text(
                      '$left',
                      style: Theme.of(context).textTheme.displaySmall
                          ?.copyWith(color: Colors.white, fontSize: 48),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _SyllableBoard extends StatelessWidget {
  const _SyllableBoard({
    required this.controller,
    required this.palette,
    required this.showBars,
  });

  final PacingController controller;
  final PlanetPalette palette;
  final bool showBars;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final item = controller.item;
    final current = controller.syllableIndex;
    final playing = controller.status == PacingStatus.playing;
    final finished = controller.status == PacingStatus.itemDone;
    var offset = 0;
    final words = <Widget>[];
    for (final word in item.words) {
      final cells = <Widget>[];
      for (final (i, syllable) in word.indexed) {
        final index = offset + i;
        final isCurrent = playing && index == current;
        final fill = finished || index < current
            ? 1.0
            : isCurrent
            ? controller.syllableProgress
            : 0.0;
        cells.add(
          _SyllableCell(
            text: syllable,
            highlighted: isCurrent,
            fill: showBars ? fill : 0,
            showBar: showBars,
            palette: palette,
          ),
        );
      }
      offset += word.length;
      words.add(
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: cells,
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.space2),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: tokens.space5,
        runSpacing: tokens.space4,
        children: words,
      ),
    );
  }
}

class _SyllableCell extends StatelessWidget {
  const _SyllableCell({
    required this.text,
    required this.highlighted,
    required this.fill,
    required this.showBar,
    required this.palette,
  });

  final String text;
  final bool highlighted;
  final double fill;
  final bool showBar;
  final PlanetPalette palette;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.headlineMedium?.copyWith(
      fontSize: 34,
      color: highlighted ? palette.dark : SozPalette.ink,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: ExcludeSemantics(
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: highlighted
                      ? palette.light.withValues(alpha: 0.55)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Text(text, textAlign: TextAlign.center, style: style),
                ),
              ),
              if (showBar)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: SizedBox(
                      height: 8,
                      child: ColoredBox(
                        color: palette.light.withValues(alpha: 0.4),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: fill.clamp(0.0, 1.0),
                          child: ColoredBox(color: palette.base),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
