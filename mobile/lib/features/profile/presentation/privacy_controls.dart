import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

import 'info_widgets.dart';

/// Optional voice permissions plus the features this version does not offer,
/// listed so the user sees everything that is (and is not) collected.
class PrivacyControls extends StatelessWidget {
  const PrivacyControls({
    super.key,
    required this.isAdult,
    required this.localAudioAllowed,
    required this.speechAnalysisAllowed,
    required this.onLocalAudioChanged,
    required this.onSpeechAnalysisChanged,
  });

  final bool isAdult;
  final bool localAudioAllowed;
  final bool speechAnalysisAllowed;
  final ValueChanged<bool>? onLocalAudioChanged;
  final ValueChanged<bool>? onSpeechAnalysisChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isAdult) ...[
          InfoCallout(
            icon: Icons.shield_rounded,
            text: l10n.profileMinorNotice,
            color: SozPalette.warning,
            background: SozPalette.warningSoft,
          ),
          SizedBox(height: tokens.space3),
        ],
        DecoratedBox(
          decoration: BoxDecoration(
            color: SozPalette.card,
            borderRadius: BorderRadius.circular(tokens.radiusLg),
            border: Border.all(color: SozPalette.line),
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: BorderRadius.circular(tokens.radiusLg),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _PermissionSwitch(
                  key: const ValueKey('privacy-local-audio'),
                  icon: Icons.mic_rounded,
                  color: SozPalette.mint,
                  title: l10n.profileLocalAudioTitle,
                  subtitle: l10n.profileLocalAudioBody,
                  value: isAdult && localAudioAllowed,
                  onChanged: isAdult ? onLocalAudioChanged : null,
                ),
                const Divider(height: 1),
                _PermissionSwitch(
                  key: const ValueKey('privacy-analysis'),
                  icon: Icons.graphic_eq_rounded,
                  color: SozPalette.sky,
                  title: l10n.profileAnalysisTitle,
                  subtitle: l10n.profileAnalysisBody,
                  value: isAdult && speechAnalysisAllowed,
                  onChanged: isAdult ? onSpeechAnalysisChanged : null,
                ),
                const Divider(height: 1),
                _PermissionSwitch(
                  key: const ValueKey('privacy-cloud'),
                  icon: Icons.cloud_off_rounded,
                  color: SozPalette.muted,
                  title: l10n.profileCloudTitle,
                  subtitle: l10n.profileCloudBody,
                  value: false,
                  onChanged: null,
                ),
                const Divider(height: 1),
                _PermissionSwitch(
                  key: const ValueKey('privacy-usage-logs'),
                  icon: Icons.visibility_off_rounded,
                  color: SozPalette.muted,
                  title: l10n.profileUsageLogsTitle,
                  subtitle: l10n.profileUsageLogsBody,
                  value: false,
                  onChanged: null,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PermissionSwitch extends StatelessWidget {
  const _PermissionSwitch({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    secondary: DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(icon, color: color, size: 22),
      ),
    ),
    title: Text(title),
    subtitle: Text(subtitle),
    value: value,
    onChanged: onChanged,
  );
}
