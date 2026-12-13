import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

import '../../domain/journey_models.dart';
import '../../domain/journey_progress.dart';
import 'galaxy_banner.dart';
import 'journey_focus.dart';
import 'map_geometry.dart';
import 'orbit_trail.dart';
import 'planet_node.dart';

/// Lets the owner of a [JourneyMap] scroll it to a planet.
final class JourneyMapController {
  void Function(JourneyLevel level, {required bool animate})? _scrollTo;

  void scrollToLevel(JourneyLevel level, {bool animate = true}) =>
      _scrollTo?.call(level, animate: animate);
}

/// The scrolling galaxy map: a banner and a winding planet path per galaxy.
/// The backdrop is painted by the owner so it can fill the whole screen.
class JourneyMap extends StatefulWidget {
  const JourneyMap({
    super.key,
    required this.progress,
    required this.scroll,
    required this.controller,
    required this.onOpenLevel,
    this.maxWidth = 560,
  });

  final JourneyProgress progress;
  final ScrollController scroll;
  final JourneyMapController controller;
  final ValueChanged<JourneyLevel> onOpenLevel;
  final double maxWidth;

  @override
  State<JourneyMap> createState() => _JourneyMapState();
}

class _JourneyMapState extends State<JourneyMap> {
  static const _bottomRoom = 104.0;

  final _nodeKeys = <String, GlobalKey>{};
  final _viewportKey = GlobalKey();
  final _offscreen = ValueNotifier<OffscreenDirection?>(null);
  bool _checkScheduled = false;

  JourneyLevel? get _target => JourneyFocus.target(widget.progress);

  GlobalKey _keyFor(JourneyLevel level) =>
      _nodeKeys.putIfAbsent(level.id, GlobalKey.new);

  @override
  void initState() {
    super.initState();
    widget.controller._scrollTo = _scrollTo;
    widget.scroll.addListener(_scheduleCheck);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final target = _target;
      if (target != null) _scrollTo(target, animate: false);
      _checkVisibility();
    });
  }

  @override
  void didUpdateWidget(JourneyMap old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller._scrollTo = null;
      widget.controller._scrollTo = _scrollTo;
    }
    if (old.scroll != widget.scroll) {
      old.scroll.removeListener(_scheduleCheck);
      widget.scroll.addListener(_scheduleCheck);
    }
  }

  @override
  void dispose() {
    widget.scroll.removeListener(_scheduleCheck);
    if (widget.controller._scrollTo == _scrollTo) {
      widget.controller._scrollTo = null;
    }
    _offscreen.dispose();
    super.dispose();
  }

  void _scrollTo(JourneyLevel level, {required bool animate}) {
    if (!mounted) return;
    if (level.number == 1 && widget.scroll.hasClients) {
      final duration = animate
          ? context.tokens.motion(context, const Duration(milliseconds: 600))
          : Duration.zero;
      if (duration == Duration.zero) {
        widget.scroll.jumpTo(0);
      } else {
        widget.scroll.animateTo(
          0,
          duration: duration,
          curve: Curves.easeInOutCubic,
        );
      }
      return;
    }
    final nodeContext = _nodeKeys[level.id]?.currentContext;
    if (nodeContext == null) return;
    Scrollable.ensureVisible(
      nodeContext,
      alignment: 0.42,
      duration: animate
          ? context.tokens.motion(context, const Duration(milliseconds: 750))
          : Duration.zero,
      curve: Curves.easeInOutCubic,
    );
  }

  void _scheduleCheck() {
    if (_checkScheduled) return;
    _checkScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScheduled = false;
      if (mounted) _checkVisibility();
    });
  }

  void _checkVisibility() {
    final target = _target;
    final viewport = _viewportKey.currentContext?.findRenderObject();
    final node = target == null
        ? null
        : _nodeKeys[target.id]?.currentContext?.findRenderObject();
    if (viewport is! RenderBox ||
        node is! RenderBox ||
        !viewport.attached ||
        !node.attached) {
      _offscreen.value = null;
      return;
    }
    final top = node.localToGlobal(Offset.zero, ancestor: viewport).dy;
    _offscreen.value = JourneyFocus.offscreen(
      itemTop: top,
      itemBottom: top + node.size.height,
      viewportHeight: viewport.size.height,
    );
  }

  @override
  Widget build(BuildContext context) {
    _scheduleCheck();
    final l10n = context.l10n;
    final catalog = widget.progress.catalog;
    final current = _target;
    final scaler = MediaQuery.textScalerOf(context);
    final metrics = NodeMetrics.forText(
      scaledFontSize: scaler.scale(planetLabelFontSize),
    );

    return Stack(
      children: [
        Positioned.fill(
          key: _viewportKey,
          child: LayoutBuilder(
            builder: (context, box) {
              final width = box.maxWidth.clamp(0.0, widget.maxWidth).toDouble();
              final geometry = MapGeometry(width: width, node: metrics);
              return Semantics(
                container: true,
                label: l10n.journeyMapLabel,
                child: SingleChildScrollView(
                  controller: widget.scroll,
                  child: Center(
                    child: SizedBox(
                      width: width,
                      child: FocusTraversalGroup(
                        child: Column(
                          children: [
                            const SizedBox(height: 8),
                            for (final galaxy in catalog.galaxies)
                              _GalaxyBlock(
                                galaxy: galaxy,
                                progress: widget.progress,
                                geometry: geometry,
                                current: current,
                                keyFor: _keyFor,
                                onOpenLevel: widget.onOpenLevel,
                              ),
                            _FinishLine(
                              done: widget.progress.currentLevel == null,
                            ),
                            const SizedBox(height: _bottomRoom),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        PositionedDirectional(
          end: 16,
          bottom: 16,
          child: ValueListenableBuilder<OffscreenDirection?>(
            valueListenable: _offscreen,
            builder: (context, direction, _) => AnimatedSwitcher(
              duration: context.tokens.motion(
                context,
                context.tokens.motionMedium,
              ),
              child: direction == null || current == null
                  ? const SizedBox.shrink()
                  : FloatingActionButton.extended(
                      key: const ValueKey('journey-jump-to-current'),
                      heroTag: null,
                      backgroundColor: SozPalette.sun,
                      foregroundColor: SozPalette.ink,
                      onPressed: () => _scrollTo(current, animate: true),
                      icon: Icon(
                        direction == OffscreenDirection.above
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                      ),
                      label: Text(l10n.journeyJumpToCurrent),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GalaxyBlock extends StatelessWidget {
  const _GalaxyBlock({
    required this.galaxy,
    required this.progress,
    required this.geometry,
    required this.current,
    required this.keyFor,
    required this.onOpenLevel,
  });

  final JourneyGalaxy galaxy;
  final JourneyProgress progress;
  final MapGeometry geometry;
  final JourneyLevel? current;
  final GlobalKey Function(JourneyLevel level) keyFor;
  final ValueChanged<JourneyLevel> onOpenLevel;

  @override
  Widget build(BuildContext context) {
    final levels = galaxy.levels;
    final section = geometry.section(
      firstJourneyIndex: JourneyFocus.firstJourneyIndexOf(galaxy),
      levelCount: levels.length,
    );
    final lit = [
      for (final level in levels) progress.of(level).isPlayable,
      if (levels.isNotEmpty)
        progress.of(levels.last).status == LevelStatus.completed,
    ];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: GalaxyBanner(galaxy: galaxy, progress: progress),
        ),
        SizedBox(
          width: geometry.width,
          height: section.height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: ExcludeSemantics(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: OrbitTrailPainter(
                        segments: section.trail(),
                        lit: lit,
                        litColor: orbitTrailLit,
                      ),
                    ),
                  ),
                ),
              ),
              for (final (index, level) in levels.indexed)
                Positioned(
                  left: section.nodeOrigin(index).dx,
                  top: section.nodeOrigin(index).dy,
                  child: KeyedSubtree(
                    key: keyFor(level),
                    child: PlanetNode(
                      progress: progress.of(level),
                      metrics: geometry.node,
                      isCurrent: level.id == current?.id,
                      onTap: () => onOpenLevel(level),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FinishLine extends StatelessWidget {
  const _FinishLine({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = done ? SozPalette.sun : Colors.white.withValues(alpha: 0.6);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Semantics(
        container: true,
        child: Column(
          children: [
            Icon(Icons.flag_rounded, size: 40, color: color),
            const SizedBox(height: 6),
            Text(
              done ? l10n.journeyFinishDone : l10n.journeyFinishPending,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
