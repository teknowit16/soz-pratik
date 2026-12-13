import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/coach/application/coach_code_controller.dart';
import 'package:soz_pratik/features/coach/presentation/coach_code_dialog.dart';
import 'package:soz_pratik/features/auth/auth.dart';
import 'package:soz_pratik/features/intake/application/intake_launch.dart';
import 'package:soz_pratik/features/intake/presentation/intake_screen.dart';
import 'package:soz_pratik/features/profile/profile.dart';
import 'package:soz_pratik/features/progress/progress.dart';
import 'package:soz_pratik/routes/recordings_screen.dart';

import '../application/external_link.dart';
import '../application/local_data_eraser.dart';
import 'safety_screen.dart';
import 'settings_widgets.dart';
import 'sources_screen.dart';

/// App version shown in About; keep in step with `pubspec.yaml`.
const appVersion = '1.0.0';

/// Settings tab body; opens profile, onboarding, recordings, sources and
/// safety pages itself.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _open(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        tokens.space5,
        tokens.space5,
        tokens.space5,
        tokens.space6,
      ),
      children: [
        Semantics(
          header: true,
          child: Text(l10n.settingsTitle, style: text.displaySmall),
        ),
        SizedBox(height: tokens.space1),
        Text(
          l10n.settingsSubtitle,
          style: text.bodyLarge?.copyWith(color: SozPalette.muted),
        ),
        SizedBox(height: tokens.space5),
        const _LanguageCard(),
        SizedBox(height: tokens.space3),
        const _ShareCard(),
        SizedBox(height: tokens.space3),
        const _CoachCodeCard(),
        SizedBox(height: tokens.space3),
        const WeeklyTargetTile(),
        SizedBox(height: tokens.space3),
        SettingsNavTile(
          key: const ValueKey('settings-profile'),
          icon: Icons.verified_user_rounded,
          color: SozPalette.teal,
          title: l10n.settingsProfileTitle,
          subtitle: l10n.settingsProfileBody,
          onTap: () => _open(
            context,
            _ProfilePage(
              onOpenOnboarding: () => _open(context, const _RedoOnboarding()),
            ),
          ),
        ),
        SettingsNavTile(
          key: const ValueKey('settings-recordings'),
          icon: Icons.mic_rounded,
          color: SozPalette.pink,
          title: l10n.settingsRecordingsTitle,
          subtitle: l10n.settingsRecordingsBody,
          onTap: () => _open(context, const RecordingsScreen()),
        ),
        SettingsNavTile(
          key: const ValueKey('settings-redo'),
          icon: Icons.replay_rounded,
          color: SozPalette.violet,
          title: l10n.settingsRedoTitle,
          subtitle: l10n.settingsRedoBody,
          onTap: () => _open(context, const _RedoOnboarding()),
        ),
        SettingsNavTile(
          key: const ValueKey('settings-intake'),
          icon: Icons.spa_rounded,
          color: SozPalette.mint,
          title: l10n.intakeSettingsTitle,
          subtitle: l10n.intakeSettingsBody,
          onTap: () => _open(context, const IntakeScreen()),
        ),
        SettingsNavTile(
          key: const ValueKey('settings-sources'),
          icon: Icons.menu_book_rounded,
          color: SozPalette.sky,
          title: l10n.settingsSourcesTitle,
          subtitle: l10n.settingsSourcesBody,
          onTap: () => _open(context, const SourcesScreen()),
        ),
        SettingsNavTile(
          key: const ValueKey('settings-safety'),
          icon: Icons.health_and_safety_rounded,
          color: SozPalette.coral,
          title: l10n.settingsSafetyTitle,
          subtitle: l10n.settingsSafetyBody,
          onTap: () => _open(context, const SafetyScreen()),
        ),
        SizedBox(height: tokens.space3),
        SectionHeader(title: l10n.settingsAboutTitle),
        SozCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: tokens.space3,
                runSpacing: tokens.space1,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(l10n.commonAppName, style: text.headlineSmall),
                  SozPill(
                    label: l10n.settingsAboutVersion(appVersion),
                    color: SozPalette.violetDark,
                  ),
                ],
              ),
              SizedBox(height: tokens.space1),
              Text(
                l10n.commonAppTagline,
                style: text.bodyMedium?.copyWith(color: SozPalette.muted),
              ),
              SizedBox(height: tokens.space2),
              Text(
                l10n.commonNotTherapy,
                style: text.bodySmall?.copyWith(color: SozPalette.muted),
              ),
              SizedBox(height: tokens.space3),
              OutlinedButton.icon(
                key: const ValueKey('settings-licenses'),
                onPressed: () => showLicensePage(
                  context: context,
                  applicationName: l10n.commonAppName,
                  applicationVersion: appVersion,
                  applicationLegalese: l10n.settingsAboutLegalese,
                ),
                icon: const Icon(Icons.description_rounded),
                label: Text(l10n.settingsAboutLicenses),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LanguageCard extends ConsumerWidget {
  const _LanguageCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final language = ref.watch(appLanguageProvider).value ?? AppLanguage.system;
    return SozCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const ExcludeSemantics(
                child: Icon(Icons.translate_rounded, color: SozPalette.sky),
              ),
              SizedBox(width: tokens.space2),
              Expanded(
                child: Text(
                  l10n.settingsLanguageTitle,
                  style: text.titleMedium,
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.space3),
          Wrap(
            key: const ValueKey('settings-language'),
            spacing: tokens.space2,
            runSpacing: tokens.space2,
            children: [
              for (final (value, label) in [
                (AppLanguage.system, l10n.commonLanguageSystem),
                (AppLanguage.tr, l10n.commonLanguageTurkish),
                (AppLanguage.en, l10n.commonLanguageEnglish),
              ])
                ChoiceChip(
                  key: ValueKey('settings-language-${value.name}'),
                  label: Text(label),
                  selected: language == value,
                  showCheckmark: false,
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onSelected: (_) =>
                      ref.read(appLanguageProvider.notifier).select(value),
                ),
            ],
          ),
          SizedBox(height: tokens.space2),
          Text(
            l10n.settingsLanguageHint,
            style: text.bodySmall?.copyWith(color: SozPalette.muted),
          ),
        ],
      ),
    );
  }
}

/// Opens the hosting dashboard where the owner sets who can open the app.
/// The app itself cannot change that setting.
class _ShareCard extends ConsumerWidget {
  const _ShareCard();

  static final _accessPage = Uri.parse(
    'https://cursor.com/dashboard/apps/soz-pratik.apps.grok.bot',
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return SozCard(
      key: const ValueKey('settings-share'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.settingsShareTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          SizedBox(height: tokens.space2),
          Text(l10n.settingsShareBody),
          SizedBox(height: tokens.space3),
          FilledButton(
            key: const ValueKey('settings-share-open'),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final failed = l10n.settingsShareFailed;
              final opened = await ref
                  .read(externalLinkLauncherProvider)
                  .open(_accessPage);
              if (!opened) {
                messenger.showSnackBar(SnackBar(content: Text(failed)));
              }
            },
            child: Text(l10n.settingsShareAction),
          ),
        ],
      ),
    );
  }
}

class _CoachCodeCard extends ConsumerWidget {
  const _CoachCodeCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final saved = ref.watch(coachCodeProvider).asData?.value;
    return SozCard(
      key: const ValueKey('settings-coach-code'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.coachCodeTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          SizedBox(height: tokens.space2),
          Text(saved == null ? l10n.coachCodeBody : l10n.coachCodeSaved),
          SizedBox(height: tokens.space3),
          FilledButton(
            key: const ValueKey('settings-coach-code-open'),
            onPressed: () => showCoachCodeDialog(context, ref),
            child: Text(l10n.coachCodeAction),
          ),
        ],
      ),
    );
  }
}

class _ProfilePage extends ConsumerWidget {
  const _ProfilePage({required this.onOpenOnboarding});

  final VoidCallback onOpenOnboarding;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.settingsProfileTitle)),
    body: ProfileSettingsScreen(
      onOpenOnboarding: onOpenOnboarding,
      onDeleteAllData: ref.read(localDataEraserProvider).eraseAll,
    ),
  );
}

class _RedoOnboarding extends ConsumerWidget {
  const _RedoOnboarding();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return OnboardingScreen(
      onDone: () {
        final navigator = Navigator.of(context);
        final start = ref.read(intakeLaunchPendingProvider);
        if (start) {
          ref.read(intakeLaunchPendingProvider.notifier).consume();
        }
        navigator.pop();
        if (start) {
          navigator.push(
            MaterialPageRoute<void>(
              builder: (_) => const IntakeScreen(initialView: IntakeView.flow),
            ),
          );
        }
      },
    );
  }
}
