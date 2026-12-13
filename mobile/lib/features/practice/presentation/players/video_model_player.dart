import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import '../../domain/exercise_run.dart';
import '../../domain/video_pose.dart';
import '../../domain/video_timeline.dart';
import '../video_labels.dart';
import '../widgets/playback_driver.dart';
import '../widgets/player_layout.dart';
import '../widgets/speaker_painter.dart';
import '../widgets/video_scrubber.dart';

enum _VideoStage { watch, tryIt }

/// An animated, captioned lesson: "watch, then try". The speaker character
/// performs each segment's action while captions and a scrubber show where
/// the lesson is; afterwards the learner works through the try-items.
class VideoModelPlayer extends StatefulWidget {
  const VideoModelPlayer({super.key, required this.run, required this.spec});

  final ExerciseRun run;
  final VideoSpec spec;

  @override
  State<VideoModelPlayer> createState() => _VideoModelPlayerState();
}

class _VideoModelPlayerState extends State<VideoModelPlayer>
    with SingleTickerProviderStateMixin {
  late final VideoTimeline _timeline = VideoTimeline(widget.spec);
  late final VideoPlaybackController _controller = VideoPlaybackController(
    _timeline,
  );
  late final VideoPoseSampler _sampler = VideoPoseSampler(_timeline);
  late final PlaybackDriver _driver;
  var _stage = _VideoStage.watch;
  final _tried = <int>{};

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

  void _goTo(_VideoStage stage) {
    _controller.pause();
    setState(() => _stage = stage);
  }

  @override
  Widget build(BuildContext context) => switch (_stage) {
    _VideoStage.watch => _WatchStage(
      key: const ValueKey('video-watch'),
      controller: _controller,
      sampler: _sampler,
      spec: widget.spec,
      palette:
          PlanetPalette.byName(widget.run.level.planet.palette) ??
          PlanetPalette.violet,
      onTry: () => _goTo(_VideoStage.tryIt),
    ),
    _VideoStage.tryIt => _TryStage(
      key: const ValueKey('video-try-stage'),
      spec: widget.spec,
      tried: _tried,
      onToggle: (index) => setState(() {
        if (!_tried.remove(index)) _tried.add(index);
      }),
      onWatchAgain: () {
        _controller.replay();
        _goTo(_VideoStage.watch);
        _controller.play();
      },
      onFinish: widget.run.finish,
    ),
  };
}

class _WatchStage extends StatelessWidget {
  const _WatchStage({
    super.key,
    required this.controller,
    required this.sampler,
    required this.spec,
    required this.palette,
    required this.onTry,
  });

  final VideoPlaybackController controller;
  final VideoPoseSampler sampler;
  final VideoSpec spec;
  final PlanetPalette palette;
  final VoidCallback onTry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final status = controller.status;
        final playing = status == VideoStatus.playing;
        final ended = status == VideoStatus.ended;
        final segment = controller.segment;
        final position = controller.position;
        final pose = sampler.sample(position, still: reduce);
        final clock = reduce
            ? 0.0
            : position.inMicroseconds / Duration.microsecondsPerSecond;
        return PlayerLayout(
          footer: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ActionBar(
                children: [
                  IconButton.outlined(
                    key: const ValueKey('video-previous'),
                    tooltip: l10n.practiceVideoPreviousSegment,
                    onPressed: () => controller.seekToSegment(
                      controller.segmentIndex > 0
                          ? controller.segmentIndex - 1
                          : 0,
                    ),
                    icon: const Icon(Icons.skip_previous_rounded),
                  ),
                  FilledButton.icon(
                    key: const ValueKey('video-toggle'),
                    onPressed: controller.togglePlay,
                    icon: Icon(
                      ended
                          ? Icons.replay_rounded
                          : playing
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                    label: Text(
                      ended
                          ? l10n.practiceVideoReplay
                          : playing
                          ? l10n.practicePause
                          : l10n.practiceVideoPlay,
                    ),
                  ),
                  IconButton.outlined(
                    key: const ValueKey('video-next'),
                    tooltip: l10n.practiceVideoNextSegment,
                    onPressed: () =>
                        controller.seekToSegment(controller.segmentIndex + 1),
                    icon: const Icon(Icons.skip_next_rounded),
                  ),
                ],
              ),
              SizedBox(height: tokens.space2),
              controller.hasWatched
                  ? FilledButton.icon(
                      key: const ValueKey('video-try'),
                      onPressed: onTry,
                      icon: const Icon(Icons.record_voice_over_rounded),
                      label: Text(l10n.practiceVideoNowYouTry),
                    )
                  : TextButton(
                      key: const ValueKey('video-skip'),
                      onPressed: onTry,
                      child: Text(l10n.practiceVideoSkip),
                    ),
            ],
          ),
          child: Column(
            children: [
              _Stage(
                controller: controller,
                pose: pose,
                clock: clock,
                palette: palette,
                technique: spec.technique,
                segment: segment,
                showPlayOverlay: !playing,
                ended: ended,
              ),
              SizedBox(height: tokens.space3),
              VideoScrubber(controller: controller, color: palette.dark),
              Row(
                children: [
                  Text(
                    formatClock(position),
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const Spacer(),
                  Text(
                    formatClock(controller.timeline.total),
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: SozPalette.muted),
                  ),
                ],
              ),
              SizedBox(height: tokens.space3),
              SegmentedButton<VideoSpeed>(
                key: const ValueKey('video-speed'),
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: VideoSpeed.slow,
                    label: Text(l10n.practiceVideoSpeedSlow),
                  ),
                  ButtonSegment(
                    value: VideoSpeed.normal,
                    label: Text(l10n.practiceVideoSpeedNormal),
                  ),
                ],
                selected: {controller.speed},
                onSelectionChanged: (value) =>
                    controller.setSpeed(value.single),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Stage extends StatelessWidget {
  const _Stage({
    required this.controller,
    required this.pose,
    required this.clock,
    required this.palette,
    required this.technique,
    required this.segment,
    required this.showPlayOverlay,
    required this.ended,
  });

  final VideoPlaybackController controller;
  final VideoPose pose;
  final double clock;
  final PlanetPalette palette;
  final VideoTechnique technique;
  final VideoSegment segment;
  final bool showPlayOverlay;
  final bool ended;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final action = segment.action;
    final actionColor = videoActionColor(action);
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: l10n.practiceVideoStageLabel(
        videoTechniqueLabel(l10n, technique),
        videoActionLabel(l10n, action),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(tokens.radiusLg),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: palette.base, width: 3),
            borderRadius: BorderRadius.circular(tokens.radiusLg),
            color: Colors.white,
          ),
          child: AspectRatio(
            aspectRatio: 1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ExcludeSemantics(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: SpeakerPainter(
                        pose: pose,
                        palette: palette,
                        clock: clock,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: tokens.space3,
                  top: tokens.space3,
                  right: tokens.space3,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: SozPill(
                      key: const ValueKey('video-action'),
                      label: videoActionLabel(l10n, action),
                      icon: videoActionIcon(action),
                      color: Colors.white,
                      background: actionColor.withValues(alpha: 0.92),
                    ),
                  ),
                ),
                Positioned(
                  left: tokens.space3,
                  right: tokens.space3,
                  bottom: tokens.space3,
                  child: Semantics(
                    liveRegion: true,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: SozPalette.space.withValues(alpha: 0.86),
                        borderRadius: BorderRadius.circular(tokens.radiusMd),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: tokens.space3,
                          vertical: tokens.space2,
                        ),
                        child: Text(
                          context.localized(segment.caption),
                          key: const ValueKey('video-caption'),
                          textAlign: TextAlign.center,
                          style: text.titleMedium?.copyWith(
                            color: Colors.white,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (showPlayOverlay)
                  Center(
                    child: Semantics(
                      button: true,
                      label: ended
                          ? l10n.practiceVideoReplay
                          : l10n.practiceVideoPlay,
                      excludeSemantics: true,
                      onTap: controller.togglePlay,
                      child: Material(
                        color: SozPalette.space.withValues(alpha: 0.55),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: controller.togglePlay,
                          child: SizedBox.square(
                            dimension: 72,
                            child: Icon(
                              ended
                                  ? Icons.replay_rounded
                                  : Icons.play_arrow_rounded,
                              size: 44,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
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

class _TryStage extends StatelessWidget {
  const _TryStage({
    super.key,
    required this.spec,
    required this.tried,
    required this.onToggle,
    required this.onWatchAgain,
    required this.onFinish,
  });

  final VideoSpec spec;
  final Set<int> tried;
  final ValueChanged<int> onToggle;
  final VoidCallback onWatchAgain;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final items = spec.tryItems;
    final allTried = tried.length >= items.length;
    return PlayerLayout(
      footer: ActionBar(
        children: [
          OutlinedButton.icon(
            key: const ValueKey('video-watch-again'),
            onPressed: onWatchAgain,
            icon: const Icon(Icons.replay_rounded),
            label: Text(l10n.practiceVideoWatchAgain),
          ),
          FilledButton.icon(
            key: const ValueKey('video-finish'),
            onPressed: allTried ? onFinish : null,
            icon: const Icon(Icons.check_rounded),
            label: Text(
              allTried
                  ? l10n.commonFinish
                  : l10n.practiceVideoTriedProgress(tried.length, items.length),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.record_voice_over_rounded,
                color: SozPalette.violetDark,
                size: 32,
              ),
              SizedBox(width: tokens.space3),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.practiceVideoNowYouTry,
                    style: text.headlineSmall,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.space2),
          Text(
            videoTechniqueLabel(l10n, spec.technique),
            style: text.titleMedium?.copyWith(color: SozPalette.violetDark),
          ),
          SizedBox(height: tokens.space4),
          SozCard(
            color: SozPalette.violetSoft,
            borderColor: SozPalette.violet.withValues(alpha: 0.3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.practiceVideoRecap, style: text.titleSmall),
                SizedBox(height: tokens.space2),
                for (final (i, segment) in spec.segments.indexed)
                  Padding(
                    padding: EdgeInsets.only(bottom: tokens.space2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          videoActionIcon(segment.action),
                          size: 20,
                          color: videoActionColor(segment.action),
                        ),
                        SizedBox(width: tokens.space2),
                        Expanded(
                          child: Text(
                            '${i + 1}. ${context.localized(segment.caption)}',
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: tokens.space4),
          if (items.isEmpty)
            SozCard(
              child: Text(l10n.practiceVideoTryFree, style: text.bodyLarge),
            )
          else ...[
            SectionHeader(title: l10n.practiceVideoTryItems),
            for (final (i, item) in items.indexed)
              Padding(
                padding: EdgeInsets.only(bottom: tokens.space3),
                child: _TryTile(
                  key: ValueKey('video-try-item-$i'),
                  label: context.localized(item),
                  done: tried.contains(i),
                  onTap: () => onToggle(i),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _TryTile extends StatelessWidget {
  const _TryTile({
    super.key,
    required this.label,
    required this.done,
    required this.onTap,
  });

  final String label;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      checked: done,
      inMutuallyExclusiveGroup: false,
      child: Material(
        color: done ? SozPalette.successSoft : SozPalette.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusMd),
          side: BorderSide(
            color: done ? SozPalette.success : SozPalette.line,
            width: 2,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(tokens.radiusMd),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.space4,
                vertical: tokens.space3,
              ),
              child: Row(
                children: [
                  Icon(
                    done
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: done ? SozPalette.success : SozPalette.muted,
                  ),
                  SizedBox(width: tokens.space3),
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.titleMedium,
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
