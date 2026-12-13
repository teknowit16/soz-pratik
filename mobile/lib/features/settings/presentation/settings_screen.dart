import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/features/auth/auth.dart';
import 'package:soz_pratik/features/profile/profile.dart';
import 'package:soz_pratik/features/progress/progress.dart';
import 'package:soz_pratik/routes/recordings_screen.dart';

/// Settings tab body; opens profile, onboarding and recordings itself.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _open(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final language = ref.watch(appLanguageProvider).value ?? AppLanguage.system;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const WeeklyTargetTile(),
        ListTile(
          leading: const Icon(Icons.translate),
          title: Text(l10n.commonLanguageTitle),
          trailing: DropdownButton<AppLanguage>(
            value: language,
            onChanged: (value) {
              if (value != null) {
                ref.read(appLanguageProvider.notifier).select(value);
              }
            },
            items: [
              DropdownMenuItem(
                value: AppLanguage.system,
                child: Text(l10n.commonLanguageSystem),
              ),
              DropdownMenuItem(
                value: AppLanguage.tr,
                child: Text(l10n.commonLanguageTurkish),
              ),
              DropdownMenuItem(
                value: AppLanguage.en,
                child: Text(l10n.commonLanguageEnglish),
              ),
            ],
          ),
        ),
        ListTile(
          leading: const Icon(Icons.person_outline),
          onTap: () => _open(
            context,
            Scaffold(appBar: AppBar(), body: const ProfileSettingsScreen()),
          ),
          title: Text(l10n.appTabSettings),
        ),
        ListTile(
          leading: const Icon(Icons.flag_outlined),
          onTap: () => _open(
            context,
            GuestOnboardingScreen(onDone: () => Navigator.of(context).pop()),
          ),
          title: Text(l10n.appTabJourney),
        ),
        ListTile(
          leading: const Icon(Icons.mic_none),
          onTap: () => _open(context, const RecordingsScreen()),
          title: Text(l10n.appTabProgress),
        ),
      ],
    );
  }
}
