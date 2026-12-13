import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';

import '../../domain/journey_models.dart';
import '../journey_labels.dart';
import '../planets/planet_sphere.dart';
import 'level_celebration.dart';

/// Shows the warp celebration and completes once the learner dismisses it.
Future<void> showLevelCelebration(
  BuildContext context,
  LevelCelebration celebration,
) => showGeneralDialog<void>(
  context: context,
  barrierDismissible: false,
  barrierLabel: context.l10n.commonClose,
  barrierColor: SozPalette.spaceDeep,
  transitionDuration: context.tokens.motion(
    context,
    context.tokens.motionMedium,
  ),
  transitionBuilder: (context, animation, _, child) =>
      FadeTransition(opacity: animation, child: child),
  pageBuilder: (context, _, _) => CelebrationOverlay(celebration: celebration),
);

/// Full-screen "warp" moment: stars streak past, the planet scales in and the
/// reward is summarised. With reduce-motion on it is a static summary.
class CelebrationOverlay extends StatefulWidget {
  const CelebrationOverlay({super.key, required this.celebration});

  final LevelCelebration celebration;

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<CelebrationOverlay>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 2400);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duration,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = widget.celebration;
    final textTheme = Theme.of(context).textTheme;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final palette =
        PlanetPalette.byName(c.level.planet.palette) ?? PlanetPalette.violet;
    final headline = c.starsAfter >= journeyMaxStars
        ? l10n.journeyCelebrateAllStars
        : c.isFirstCompletion
        ? l10n.journeyCelebrateComplete
        : l10n.journeyCelebrateNewStar;
    final unlocked = c.unlockedLevel;
    final hasNext = unlocked != null;

    return Material(
      color: SozPalette.spaceDeep,
      child: Stack(
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: WarpPainter(
                    progress: _controller,
                    animate: !reduced,
                    tint: palette.light,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      final t = _controller.value;
                      final planetScale = Curves.elasticOut.transform(
                        ((t - 0.1) / 0.5).clamp(0.0, 1.0),
                      );
                      final reveal = Curves.easeOut.transform(
                        ((t - 0.5) / 0.35).clamp(0.0, 1.0),
                      );
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Transform.scale(
                            scale: planetScale,
                            child: PlanetSphere(
                              look: c.level.planet,
                              size: 150,
                              variant: c.level.number,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Opacity(
                            opacity: reveal,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Semantics(
                                  header: true,
                                  liveRegion: true,
                                  child: Text(
                                    headline,
                                    textAlign: TextAlign.center,
                                    style: textTheme.headlineMedium?.copyWith(
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${l10n.commonLevelNumber(c.level.number)} · '
                                  '${context.localized(c.level.title)}',
                                  textAlign: TextAlign.center,
                                  style: textTheme.titleMedium?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.85),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Semantics(
                                  label: l10n.journeyCelebrateStars(
                                    c.starsAfter,
                                    journeyMaxStars,
                                  ),
                                  child: ExcludeSemantics(
                                    child: StarRow(
                                      stars: c.starsAfter,
                                      size: 44,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                if (c.xpGained > 0)
                                  SozPill(
                                    label: l10n.journeyCelebrateXp(c.xpGained),
                                    icon: Icons.bolt_rounded,
                                    color: SozPalette.ink,
                                    background: SozPalette.sun,
                                  ),
                                if (c.journeyCompleted) ...[
                                  const SizedBox(height: 16),
                                  Text(
                                    l10n.journeyCelebrateJourneyDone,
                                    textAlign: TextAlign.center,
                                    style: textTheme.bodyLarge?.copyWith(
                                      color: Colors.white,
                                    ),
                                  ),
                                ] else if (unlocked != null)
                                  _UnlockedCard(
                                    level: unlocked,
                                    galaxy: c.unlockedGalaxy,
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),
                          Opacity(
                            opacity: reveal,
                            child: SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                key: const ValueKey('celebration-continue'),
                                onPressed: () => Navigator.of(context).pop(),
                                icon: Icon(
                                  hasNext
                                      ? Icons.rocket_launch_rounded
                                      : Icons.check_rounded,
                                ),
                                label: Text(
                                  hasNext
                                      ? l10n.journeyCelebrateFlyNext
                                      : l10n.commonContinue,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UnlockedCard extends StatelessWidget {
  const _UnlockedCard({required this.level, required this.galaxy});

  final JourneyLevel level;
  final JourneyGalaxy? galaxy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final caption = galaxy == null
        ? l10n.journeyCelebrateUnlockedPlanet
        : l10n.journeyCelebrateUnlockedGalaxy(context.localized(galaxy!.title));
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(context.tokens.radiusMd),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PlanetSphere(look: level.planet, size: 52, variant: level.number),
              const SizedBox(width: 12),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      caption,
                      style: textTheme.labelMedium?.copyWith(
                        color: SozPalette.sun,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '${l10n.commonLevelNumber(level.number)} · '
                      '${context.localized(level.title)}',
                      style: textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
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

/// Stars streaking away from the centre. At rest (`animate == false`) it
/// draws a calm, static sky instead.
final class WarpPainter extends CustomPainter {
  WarpPainter({
    required this.progress,
    required this.animate,
    required this.tint,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final bool animate;
  final Color tint;

  static const _count = 70;
  static final List<({double angle, double speed, double phase})> _stars = () {
    final random = math.Random(0xC0FFEE);
    return [
      for (var i = 0; i < _count; i++)
        (
          angle: random.nextDouble() * math.pi * 2,
          speed: 0.5 + random.nextDouble() * 0.9,
          phase: random.nextDouble(),
        ),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final reach = size.longestSide * 0.75;
    final rush = animate ? Curves.easeOut.transform(1 - progress.value) : 0.0;
    final paint = Paint()..strokeCap = StrokeCap.round;
    for (final star in _stars) {
      final base = animate
          ? ((progress.value * 1.8 * star.speed) + star.phase) % 1.0
          : star.phase;
      final distance = reach * base * base;
      final streak = (4 + 90 * rush * star.speed) * base;
      final direction = Offset.fromDirection(star.angle);
      paint
        ..strokeWidth = 1 + 2 * base
        ..color = Color.lerp(
          Colors.white,
          tint,
          0.35 * star.speed,
        )!.withValues(alpha: 0.25 + 0.7 * base);
      canvas.drawLine(
        centre + direction * distance,
        centre + direction * (distance + streak),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(WarpPainter old) =>
      old.animate != animate || old.tint != tint || old.progress != progress;
}
