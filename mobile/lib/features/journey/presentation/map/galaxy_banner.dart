import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';

import '../../domain/journey_models.dart';
import '../../domain/journey_progress.dart';

/// Banner introducing a galaxy: number, title, goal and a progress ring, or
/// the level that must be finished first while it is still locked.
class GalaxyBanner extends StatelessWidget {
  const GalaxyBanner({super.key, required this.galaxy, required this.progress});

  final JourneyGalaxy galaxy;
  final JourneyProgress progress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final palette =
        PlanetPalette.byName(galaxy.palette) ?? PlanetPalette.violet;
    final unlocked = progress.isGalaxyUnlocked(galaxy);
    final total = galaxy.levels.length;
    final done = galaxy.levels
        .where((level) => progress.of(level).status == LevelStatus.completed)
        .length;
    final completed = total > 0 && done == total;
    final accent = unlocked ? palette.base : const Color(0xFF9C98C4);
    final unlockLevel = galaxy.levels.isEmpty
        ? 0
        : galaxy.levels.first.number - 1;

    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      header: true,
      label: [
        l10n.commonGalaxyNumber(galaxy.number),
        context.localized(galaxy.title),
        context.localized(galaxy.subtitle),
        if (!unlocked) l10n.journeyGalaxyLocked(unlockLevel),
        if (unlocked) l10n.journeyGalaxyProgressSemantics(done, total),
      ].join('. '),
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(tokens.radiusLg),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(
                SozPalette.spaceDeep,
                unlocked ? palette.dark : const Color(0xFF4A4670),
                0.6,
              )!,
              SozPalette.spaceDeep.withValues(alpha: 0.92),
            ],
          ),
          border: Border.all(color: accent.withValues(alpha: 0.7), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: unlocked ? 0.28 : 0.1),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(tokens.space4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: tokens.space2,
                      runSpacing: tokens.space1,
                      children: [
                        SozPill(
                          label: l10n.commonGalaxyNumber(galaxy.number),
                          icon: Icons.public_rounded,
                          color: SozPalette.ink,
                          background: accent,
                        ),
                        SozPill(
                          label: l10n.journeyGalaxyPlanets(total),
                          color: Colors.white,
                          background: Colors.white.withValues(alpha: 0.14),
                        ),
                      ],
                    ),
                    SizedBox(height: tokens.space3),
                    Text(
                      context.localized(galaxy.title),
                      style: textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.localized(galaxy.subtitle),
                      style: textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: tokens.space3),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${l10n.journeyGalaxyGoal}: ',
                            style: TextStyle(
                              color: accent,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          TextSpan(text: context.localized(galaxy.goal)),
                        ],
                      ),
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                        height: 1.4,
                      ),
                    ),
                    if (!unlocked) ...[
                      SizedBox(height: tokens.space3),
                      _StatusLine(
                        icon: Icons.lock_rounded,
                        text: l10n.journeyGalaxyLocked(unlockLevel),
                        color: Colors.white,
                      ),
                    ] else if (completed) ...[
                      SizedBox(height: tokens.space3),
                      _StatusLine(
                        icon: Icons.check_circle_rounded,
                        text: l10n.journeyGalaxyCompleted,
                        color: SozPalette.mint,
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: tokens.space3),
              ExcludeSemantics(
                child: ProgressRing(
                  value: total == 0 ? 0 : done / total,
                  size: 64,
                  stroke: 7,
                  color: accent,
                  track: Colors.white.withValues(alpha: 0.16),
                  child: unlocked
                      ? Padding(
                          padding: const EdgeInsets.all(10),
                          child: FittedBox(
                            child: Text(
                              l10n.journeyGalaxyProgress(done, total),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        )
                      : const Icon(
                          Icons.lock_rounded,
                          color: Colors.white,
                          size: 24,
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

class _StatusLine extends StatelessWidget {
  const _StatusLine({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 18, color: color),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color),
        ),
      ),
    ],
  );
}
