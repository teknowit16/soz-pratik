import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';

/// Supportive reply plus an emergency-number card, shown instead of a normal
/// bubble when a message suggested the user may be in danger.
class CrisisCard extends StatelessWidget {
  const CrisisCard({super.key, required this.text, this.announce = false});

  final String text;
  final bool announce;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        container: true,
        liveRegion: announce,
        label:
            '${l10n.coachCrisisCardTitle}. $text '
            '${l10n.coachCrisisCardBody}',
        child: ExcludeSemantics(
          child: SozCard(
            color: SozPalette.dangerSoft,
            borderColor: SozPalette.danger,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.health_and_safety_rounded,
                      color: SozPalette.danger,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.coachCrisisCardTitle,
                        style: textTheme.titleMedium?.copyWith(
                          color: const Color(0xFF7A1A1E),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(text, style: textTheme.bodyLarge),
                const SizedBox(height: 12),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(
                      context.tokens.radiusSm,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Text(
                          '112',
                          style: textTheme.headlineSmall?.copyWith(
                            color: SozPalette.danger,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l10n.coachCrisisCardBody,
                            style: textTheme.bodyMedium,
                          ),
                        ),
                      ],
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
