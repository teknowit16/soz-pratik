import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';

import '../../domain/journey_progress.dart';
import '../journey_labels.dart';
import '../planets/planet_sphere.dart';
import 'map_geometry.dart';

/// Font size of the level title under a planet, before text scaling.
const double planetLabelFontSize = 13;

/// One tappable planet on the map with its status visuals: lock, pulsing
/// glow and speech bubble, progress ring, or stars and check.
class PlanetNode extends StatefulWidget {
  const PlanetNode({
    super.key,
    required this.progress,
    required this.metrics,
    required this.isCurrent,
    required this.onTap,
  });

  final LevelProgress progress;
  final NodeMetrics metrics;

  /// Whether this is the level the learner should work on next.
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  State<PlanetNode> createState() => _PlanetNodeState();
}

class _PlanetNodeState extends State<PlanetNode>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
    value: 0.5,
  );

  bool get _wantsAnimation => widget.isCurrent && widget.progress.isPlayable;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(PlanetNode old) {
    super.didUpdateWidget(old);
    _syncAnimation();
  }

  void _syncAnimation() {
    final animate = _wantsAnimation && !MediaQuery.disableAnimationsOf(context);
    if (animate && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!animate && _pulse.isAnimating) {
      _pulse
        ..stop()
        ..value = 0.5;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final progress = widget.progress;
    final level = progress.level;
    final m = widget.metrics;
    final palette =
        PlanetPalette.byName(level.planet.palette) ?? PlanetPalette.violet;
    final title = context.localized(level.title);
    var label = l10n.journeyLevelSemantics(
      level.number,
      title,
      levelStatusLabel(l10n, progress),
    );
    if (widget.isCurrent) label = '$label. ${l10n.journeyMarkerHere}';

    return Semantics(
      button: true,
      enabled: true,
      label: label,
      onTap: widget.onTap,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(28),
          focusColor: Colors.white.withValues(alpha: 0.18),
          hoverColor: Colors.white.withValues(alpha: 0.08),
          child: SizedBox(
            width: m.width,
            height: m.height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (_wantsAnimation)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: m.bubbleZone,
                    child: _Bubble(
                      animation: _pulse,
                      label: progress.status == LevelStatus.inProgress
                          ? l10n.journeyBubbleContinue
                          : l10n.journeyBubbleStart,
                    ),
                  ),
                Positioned(
                  top: m.planetTop,
                  left: (m.width - m.planetSize) / 2,
                  width: m.planetSize,
                  height: m.planetSize,
                  child: _PlanetBody(
                    progress: progress,
                    palette: palette,
                    isCurrent: widget.isCurrent,
                    pulse: _pulse,
                  ),
                ),
                if (progress.status == LevelStatus.completed)
                  Positioned(
                    top: m.planetTop + m.planetSize + 3,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: StarRow(stars: progress.stars, size: 21),
                    ),
                  ),
                Positioned(
                  top: m.planetTop + m.planetSize + m.starsHeight,
                  left: 4,
                  right: 4,
                  height: m.labelHeight,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: planetLabelFontSize,
                      height: 1.25,
                      fontWeight: FontWeight.w800,
                      color: progress.isPlayable
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.62),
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

class _PlanetBody extends StatelessWidget {
  const _PlanetBody({
    required this.progress,
    required this.palette,
    required this.isCurrent,
    required this.pulse,
  });

  final LevelProgress progress;
  final PlanetPalette palette;
  final bool isCurrent;
  final Animation<double> pulse;

  @override
  Widget build(BuildContext context) {
    final level = progress.level;
    final status = progress.status;
    final locked = status == LevelStatus.locked;
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.maxWidth;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            if (isCurrent)
              Positioned.fill(
                child: RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: pulse,
                    builder: (context, _) => DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: palette.base.withValues(
                              alpha: 0.35 + 0.3 * pulse.value,
                            ),
                            blurRadius: 16 + 16 * pulse.value,
                            spreadRadius: 2 + 7 * pulse.value,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            Positioned.fill(
              child: PlanetSphere(
                look: level.planet,
                size: size,
                locked: locked,
                variant: level.number,
              ),
            ),
            if (status == LevelStatus.inProgress)
              Positioned(
                left: -7,
                top: -7,
                child: ProgressRing(
                  value: progress.ratio,
                  size: size + 14,
                  stroke: 6,
                  color: SozPalette.sun,
                  track: Colors.white.withValues(alpha: 0.2),
                ),
              ),
            Positioned.fill(
              child: Center(
                child: Text(
                  '${level.number}',
                  style: TextStyle(
                    fontSize: size * 0.34,
                    fontWeight: FontWeight.w900,
                    color: Colors.white.withValues(alpha: locked ? 0.8 : 1),
                    shadows: [
                      Shadow(
                        color: palette.dark.withValues(alpha: 0.9),
                        blurRadius: 6,
                      ),
                      const Shadow(color: Color(0x66000000), blurRadius: 2),
                    ],
                  ),
                ),
              ),
            ),
            if (locked)
              const Positioned(
                right: -2,
                bottom: -2,
                child: _Badge(
                  icon: Icons.lock_rounded,
                  background: Color(0xFF3A3470),
                  foreground: Colors.white,
                ),
              ),
            if (status == LevelStatus.completed)
              const Positioned(
                right: -2,
                bottom: -2,
                child: _Badge(
                  icon: Icons.check_rounded,
                  background: SozPalette.success,
                  foreground: Colors.white,
                ),
              ),
            if (isCurrent && progress.isPlayable)
              const Positioned(
                left: -10,
                top: -6,
                child: _Badge(
                  icon: Icons.rocket_launch_rounded,
                  background: SozPalette.sun,
                  foreground: SozPalette.ink,
                  size: 34,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.icon,
    required this.background,
    required this.foreground,
    this.size = 28,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: background,
      shape: BoxShape.circle,
      border: Border.all(color: SozPalette.spaceDeep, width: 2),
    ),
    child: SizedBox.square(
      dimension: size,
      child: Icon(icon, size: size * 0.58, color: foreground),
    ),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.animation, required this.label});

  final Animation<double> animation;
  final String label;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    builder: (context, child) => Transform.translate(
      offset: Offset(0, -3 * animation.value),
      child: child,
    ),
    child: Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: planetLabelFontSize,
                    fontWeight: FontWeight.w900,
                    color: SozPalette.violetDark,
                  ),
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -5),
              child: Transform.rotate(
                angle: math.pi / 4,
                child: const SizedBox.square(
                  dimension: 9,
                  child: ColoredBox(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
