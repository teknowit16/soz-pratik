import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import 'widgets/player_layout.dart';
import 'widgets/sources_sheet.dart';

/// What an exercise is about, how to do it and what to watch out for, shown
/// before it starts.
class RunnerIntro extends StatelessWidget {
  const RunnerIntro({
    super.key,
    required this.exercise,
    required this.sources,
    required this.onStart,
  });

  final JourneyExercise exercise;
  final List<SourceRef> sources;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final caution = exercise.caution;
    return PlayerLayout(
      footer: ActionBar(
        children: [
          FilledButton.icon(
            key: const ValueKey('runner-start'),
            onPressed: onStart,
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(l10n.commonStart),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: tokens.space2,
            runSpacing: tokens.space2,
            children: [
              SozPill(
                label: l10n.commonMinutes(exercise.minutes),
                icon: Icons.schedule_rounded,
                color: SozPalette.violetDark,
              ),
              SozPill(
                label: l10n.commonXp(exercise.xp),
                icon: Icons.bolt_rounded,
                color: SozPalette.warning,
              ),
              if (sources.isNotEmpty)
                ActionChip(
                  key: const ValueKey('runner-sources'),
                  avatar: const Icon(Icons.menu_book_rounded, size: 18),
                  label: Text(l10n.practiceRunnerSourcesCount(sources.length)),
                  onPressed: () => showSourcesSheet(context, sources),
                ),
            ],
          ),
          SizedBox(height: tokens.space4),
          SozCard(
            color: SozPalette.violetSoft,
            borderColor: SozPalette.violet.withValues(alpha: 0.25),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.flag_rounded, color: SozPalette.violetDark),
                SizedBox(width: tokens.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.practiceRunnerGoal, style: text.titleSmall),
                      SizedBox(height: tokens.space1),
                      Text(
                        context.localized(exercise.goal),
                        style: text.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (caution != null) ...[
            SizedBox(height: tokens.space3),
            Semantics(
              container: true,
              child: SozCard(
                key: const ValueKey('runner-caution'),
                color: SozPalette.warningSoft,
                borderColor: SozPalette.warning,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.health_and_safety_rounded,
                      color: SozPalette.warning,
                    ),
                    SizedBox(width: tokens.space3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.practiceRunnerCaution,
                            style: text.titleSmall,
                          ),
                          SizedBox(height: tokens.space1),
                          Text(context.localized(caution)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          SizedBox(height: tokens.space4),
          SectionHeader(title: l10n.practiceRunnerHowTo),
          for (final (i, step) in exercise.instructions.indexed)
            Padding(
              padding: EdgeInsets.only(bottom: tokens.space3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: SozPalette.violet,
                    child: Text(
                      '${i + 1}',
                      style: text.labelLarge?.copyWith(color: Colors.white),
                    ),
                  ),
                  SizedBox(width: tokens.space3),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        context.localized(step),
                        style: text.bodyLarge,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
