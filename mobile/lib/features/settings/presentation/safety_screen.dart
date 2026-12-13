import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/profile/profile.dart';

/// When to see a speech-language pathologist, safety during exercises and
/// emergency guidance. Always reachable from Settings.
class SafetyScreen extends StatelessWidget {
  const SafetyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsSafetyTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: EdgeInsets.all(tokens.space5),
              children: [
                InfoCallout(
                  key: const ValueKey('safety-not-therapy'),
                  icon: Icons.healing_rounded,
                  text: l10n.settingsSafetyLead,
                ),
                SizedBox(height: tokens.space5),
                SectionHeader(title: l10n.settingsSafetySlpTitle),
                for (final line in [
                  l10n.settingsSafetySlpBody1,
                  l10n.settingsSafetySlpBody2,
                  l10n.settingsSafetySlpBody3,
                ])
                  Padding(
                    padding: EdgeInsets.only(bottom: tokens.space2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2, right: 8),
                          child: Icon(
                            Icons.check_circle_rounded,
                            size: 20,
                            color: SozPalette.mint,
                          ),
                        ),
                        Expanded(child: Text(line, style: text.bodyLarge)),
                      ],
                    ),
                  ),
                SizedBox(height: tokens.space4),
                SectionHeader(title: l10n.settingsSafetyMedicalTitle),
                Text(l10n.settingsSafetyMedicalBody, style: text.bodyLarge),
                SizedBox(height: tokens.space5),
                SectionHeader(title: l10n.settingsSafetyStopTitle),
                Text(l10n.settingsSafetyStopBody, style: text.bodyLarge),
                SizedBox(height: tokens.space5),
                SozCard(
                  key: const ValueKey('safety-crisis'),
                  color: SozPalette.dangerSoft,
                  borderColor: SozPalette.danger.withValues(alpha: 0.4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const ExcludeSemantics(
                            child: Icon(
                              Icons.emergency_rounded,
                              color: SozPalette.danger,
                            ),
                          ),
                          SizedBox(width: tokens.space2),
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text(
                                l10n.settingsSafetyCrisisTitle,
                                style: text.titleMedium,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: tokens.space2),
                      Text(l10n.settingsSafetyCrisisBody),
                    ],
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
