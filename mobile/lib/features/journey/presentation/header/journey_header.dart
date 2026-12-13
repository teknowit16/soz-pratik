import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/engagement/presentation/rank_line.dart';
import 'package:soz_pratik/features/progress/progress.dart';

/// Streak, total XP and weekly-goal ring. Compact on phones; wide layouts add
/// a small caption under each value.
class JourneyHeader extends ConsumerWidget {
  const JourneyHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider).value;
    final now = ref.watch(clockProvider)();
    return JourneyStats(
      streakDays: progress?.streakDays(now) ?? 0,
      totalXp: progress?.totalXp ?? 0,
      weeklyMinutes: progress?.weeklyMinutes(now) ?? 0,
      weeklyTarget: progress?.weeklyTarget ?? PracticeProgress.defaultTarget,
    );
  }
}

class JourneyStats extends StatelessWidget {
  const JourneyStats({
    super.key,
    required this.streakDays,
    required this.totalXp,
    required this.weeklyMinutes,
    required this.weeklyTarget,
  });

  final int streakDays;
  final int totalXp;
  final int weeklyMinutes;
  final int weeklyTarget;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final wide = MediaQuery.sizeOf(context).width >= 600;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(context.tokens.radiusLg),
              border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _Stat(
                    semantics: l10n.journeyHeaderStreak(streakDays),
                    caption: wide ? l10n.journeyHeaderStreakLabel : null,
                    leading: Icon(
                      Icons.local_fire_department_rounded,
                      size: 28,
                      color: streakDays > 0
                          ? SozPalette.orange
                          : Colors.white.withValues(alpha: 0.45),
                    ),
                    value: '$streakDays',
                  ),
                  _Stat(
                    semantics: l10n.journeyHeaderXpSemantics(totalXp),
                    caption: wide ? l10n.journeyHeaderXpLabel : null,
                    leading: const Icon(
                      Icons.bolt_rounded,
                      size: 28,
                      color: SozPalette.sun,
                    ),
                    value: l10n.journeyHeaderXp(totalXp),
                  ),
                  _Stat(
                    semantics: l10n.journeyHeaderWeekSemantics(
                      weeklyMinutes,
                      weeklyTarget,
                    ),
                    caption: wide ? l10n.journeyHeaderWeekLabel : null,
                    leading: ProgressRing(
                      value: weeklyTarget == 0
                          ? 0
                          : weeklyMinutes / weeklyTarget,
                      size: 30,
                      stroke: 5,
                      color: SozPalette.mint,
                      track: Colors.white.withValues(alpha: 0.2),
                    ),
                    value: l10n.journeyHeaderWeek(weeklyMinutes, weeklyTarget),
                  ),
                ],
              ),
            ),
          ),
          const RankLine(),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.semantics,
    required this.leading,
    required this.value,
    this.caption,
  });

  final String semantics;
  final Widget leading;
  final String value;
  final String? caption;

  @override
  Widget build(BuildContext context) => Flexible(
    child: Semantics(
      container: true,
      label: semantics,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              leading,
              const SizedBox(width: 6),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (caption != null)
                    Text(
                      caption!,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
