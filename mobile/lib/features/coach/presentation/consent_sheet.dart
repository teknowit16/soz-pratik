import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

import '../application/coach_providers.dart';

/// Makes sure the user has decided about AI replies before a message may be
/// sent to the server. Returns whether AI replies are allowed.
///
/// The sheet is shown only while no decision is stored. A stored refusal
/// returns false without asking again; the Coach tab offers a way to change it.
/// Dismissing the sheet without choosing returns false and stores nothing.
///
/// With [askAgain], a stored refusal does not end the question: the user has
/// just asked for something that needs AI (a voice message, "allow AI"), so
/// the sheet is shown again.
Future<bool> ensureCoachConsent(
  BuildContext context,
  WidgetRef ref, {
  bool askAgain = false,
}) async {
  final notifier = ref.read(coachConsentProvider.notifier);
  if (await notifier.isGranted()) return true;
  if (!askAgain && ref.read(coachConsentProvider).value != null) return false;
  if (!context.mounted) return false;
  return await showCoachConsentSheet(context) ?? false;
}

/// Opens the consent sheet. Resolves to the stored decision (true when AI is
/// allowed), or null when the sheet was dismissed without choosing.
Future<bool?> showCoachConsentSheet(BuildContext context) =>
    showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const CoachConsentSheet(),
    );

class CoachConsentSheet extends ConsumerStatefulWidget {
  const CoachConsentSheet({super.key});

  @override
  ConsumerState<CoachConsentSheet> createState() => _CoachConsentSheetState();
}

class _CoachConsentSheetState extends ConsumerState<CoachConsentSheet> {
  bool _saving = false;
  bool _failed = false;

  Future<void> _decide(bool granted) async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await ref.read(coachConsentProvider.notifier).decide(granted: granted);
      if (mounted) Navigator.of(context).pop(granted);
    } on Exception {
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final granted = ref.watch(coachConsentProvider).value?.granted ?? false;
    final points = [
      (Icons.edit_note_rounded, l10n.coachConsentSent),
      (Icons.dns_rounded, l10n.coachConsentRecipient),
      (Icons.delete_sweep_rounded, l10n.coachConsentStorage),
      (Icons.badge_outlined, l10n.coachConsentPersonal),
      (Icons.error_outline_rounded, l10n.coachConsentMistakes),
      (Icons.healing_rounded, l10n.coachConsentNotTherapy),
    ];
    final buttons = <Widget>[
      if (granted) ...[
        OutlinedButton(
          onPressed: _saving ? null : () => _decide(false),
          child: Text(l10n.coachConsentWithdraw),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(true),
          child: Text(l10n.commonClose),
        ),
      ] else ...[
        FilledButton(
          onPressed: _saving ? null : () => _decide(true),
          child: Text(l10n.coachConsentAllow),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: _saving ? null : () => _decide(false),
          child: Text(l10n.coachConsentDecline),
        ),
      ],
    ];
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.coachConsentTitle,
                      style: text.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(l10n.coachConsentIntro, style: text.bodyLarge),
                  const SizedBox(height: 16),
                  for (final (icon, label) in points)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(icon, color: SozPalette.violet),
                          const SizedBox(width: 12),
                          Expanded(child: Text(label, style: text.bodyMedium)),
                        ],
                      ),
                    ),
                  Text(
                    granted
                        ? l10n.coachConsentGrantedNote
                        : l10n.coachConsentOfflineNote,
                    style: text.bodySmall?.copyWith(color: SozPalette.muted),
                  ),
                ],
              ),
            ),
          ),
          if (_failed) ...[
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: Text(
                l10n.coachConsentSaveFailed,
                style: text.bodyMedium?.copyWith(color: SozPalette.danger),
              ),
            ),
          ],
          const SizedBox(height: 16),
          ...buttons,
        ],
      ),
    );
  }
}
