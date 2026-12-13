import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

import '../domain/privacy_consent.dart';
import 'info_widgets.dart';

/// First layer of the privacy notice: five short facts shown before consent.
class PrivacySummary extends StatelessWidget {
  const PrivacySummary({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InfoRow(
          icon: Icons.phone_android_rounded,
          color: SozPalette.violet,
          title: l10n.profileSummaryDeviceTitle,
          body: l10n.profileSummaryDeviceBody,
        ),
        InfoRow(
          icon: Icons.mic_rounded,
          color: SozPalette.mint,
          title: l10n.profileSummaryAudioTitle,
          body: l10n.profileSummaryAudioBody,
        ),
        InfoRow(
          icon: Icons.forum_rounded,
          color: SozPalette.coral,
          title: l10n.profileSummaryCoachTitle,
          body: l10n.profileSummaryCoachBody,
        ),
        InfoRow(
          icon: Icons.visibility_off_rounded,
          color: SozPalette.sky,
          title: l10n.profileSummaryTrackingTitle,
          body: l10n.profileSummaryTrackingBody,
        ),
        InfoRow(
          icon: Icons.delete_sweep_rounded,
          color: SozPalette.pink,
          title: l10n.profileSummaryControlTitle,
          body: l10n.profileSummaryControlBody,
        ),
      ],
    );
  }
}

/// Second layer: the full notice in a bottom sheet.
Future<void> showPrivacyNotice(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const FractionallySizedBox(
        heightFactor: 0.9,
        child: SafeArea(top: false, child: _PrivacyNoticeContents()),
      ),
    );

class _PrivacyNoticeContents extends StatelessWidget {
  const _PrivacyNoticeContents();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final sections = [
      (l10n.profileNoticeDataTitle, l10n.profileNoticeDataBody),
      (l10n.profileNoticePurposeTitle, l10n.profileNoticePurposeBody),
      (l10n.profileNoticeWhereTitle, l10n.profileNoticeWhereBody),
      (l10n.profileNoticeAudioTitle, l10n.profileNoticeAudioBody),
      (l10n.profileNoticeCoachTitle, l10n.profileNoticeCoachBody),
      (l10n.profileNoticeMinorsTitle, l10n.profileNoticeMinorsBody),
      (l10n.profileNoticeRightsTitle, l10n.profileNoticeRightsBody),
    ];
    return ListView(
      padding: EdgeInsets.fromLTRB(
        tokens.space5,
        tokens.space1,
        tokens.space5,
        tokens.space5,
      ),
      children: [
        Semantics(
          header: true,
          child: Text(l10n.profileNoticeTitle, style: text.headlineMedium),
        ),
        SizedBox(height: tokens.space3),
        Text(l10n.profileNoticeIntro),
        SizedBox(height: tokens.space5),
        for (final (title, body) in sections)
          Padding(
            padding: EdgeInsets.only(bottom: tokens.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: text.titleMedium),
                ),
                SizedBox(height: tokens.space1),
                Text(body),
              ],
            ),
          ),
        Text(
          l10n.profileNoticeVersion(PrivacyConsent.currentNoticeVersion),
          style: text.bodySmall?.copyWith(color: SozPalette.muted),
        ),
        SizedBox(height: tokens.space4),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonClose),
        ),
      ],
    );
  }
}
