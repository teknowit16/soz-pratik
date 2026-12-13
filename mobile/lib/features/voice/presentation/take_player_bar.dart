import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/audio/audio.dart';

/// `m:ss` for recording and playback clocks.
String formatClock(Duration duration) {
  final seconds = duration.inSeconds;
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

/// Play/pause control, progress and clock for one stored take.
class TakePlayerBar extends ConsumerStatefulWidget {
  const TakePlayerBar({
    super.key,
    required this.store,
    required this.takeId,
    required this.duration,
    this.onDark = false,
  });

  /// The store holding the take (saved takes or unsaved drafts).
  final TakeStore store;
  final String takeId;
  final Duration duration;

  /// Use light-on-dark colours.
  final bool onDark;

  @override
  ConsumerState<TakePlayerBar> createState() => _TakePlayerBarState();
}

class _TakePlayerBarState extends ConsumerState<TakePlayerBar> {
  late TakePlayback _playback = _create();

  TakePlayback _create() => TakePlayback(
    store: widget.store,
    takeId: widget.takeId,
    createPlayer: ref.read(takePlayerFactoryProvider),
    focus: ref.read(audioFocusProvider),
    duration: widget.duration,
  );

  @override
  void didUpdateWidget(TakePlayerBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.takeId != widget.takeId ||
        oldWidget.store != widget.store ||
        oldWidget.duration != widget.duration) {
      _playback.dispose();
      _playback = _create();
    }
  }

  @override
  void dispose() {
    _playback.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final foreground = widget.onDark ? Colors.white : SozPalette.ink;
    final secondary = widget.onDark ? SozPalette.violetSoft : SozPalette.muted;
    return ListenableBuilder(
      listenable: _playback,
      builder: (context, _) {
        final phase = _playback.phase;
        final loading = phase == PlaybackPhase.loading;
        final total = _playback.duration ?? widget.duration;
        final problem = switch (phase) {
          PlaybackPhase.missing => l10n.voicePlaybackMissing,
          PlaybackPhase.failed => l10n.voicePlaybackFailed,
          _ => null,
        };
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Semantics(
                  button: true,
                  label: _playback.isPlaying ? l10n.voicePause : l10n.voicePlay,
                  excludeSemantics: true,
                  child: SizedBox.square(
                    dimension: 52,
                    child: IconButton.filled(
                      key: const ValueKey('take-play'),
                      style: IconButton.styleFrom(
                        backgroundColor: SozPalette.mint,
                        foregroundColor: SozPalette.ink,
                      ),
                      onPressed: loading ? null : _playback.toggle,
                      icon: loading
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              _playback.isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 28,
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ExcludeSemantics(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        minHeight: 8,
                        value: _playback.progress,
                        color: SozPalette.mint,
                        backgroundColor: widget.onDark
                            ? Colors.white24
                            : SozPalette.violetSoft,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Semantics(
                  label: l10n.voicePlaybackClock(
                    formatClock(_playback.position),
                    formatClock(total),
                  ),
                  excludeSemantics: true,
                  child: Text(
                    '${formatClock(_playback.position)} / ${formatClock(total)}',
                    style: TextStyle(
                      color: foreground,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
            if (problem != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Semantics(
                  liveRegion: true,
                  child: Text(problem, style: TextStyle(color: secondary)),
                ),
              ),
          ],
        );
      },
    );
  }
}
