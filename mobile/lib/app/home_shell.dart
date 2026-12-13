import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/features/auth/auth.dart';
import 'package:soz_pratik/features/coach/coach.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/practice/practice.dart';
import 'package:soz_pratik/features/profile/profile.dart';
import 'package:soz_pratik/features/progress/progress.dart';
import 'package:soz_pratik/routes/recordings_screen.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _tab = 0;

  void _open(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  String _describe(BuildContext context, PracticeEntry entry) {
    final catalog = ref.read(journeyCatalogProvider).value;
    final exercise = catalog?.exercise(entry.activityId);
    if (exercise != null) return context.localized(exercise.title);
    return entry.legacyTitle ?? entry.activityId;
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(guestSessionProvider);
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: switch (_tab) {
              0 => _JourneyList(
                onOpenExercise: (exercise, level) => _open(
                  ExerciseRunnerScreen(exercise: exercise, level: level),
                ),
              ),
              1 => const PracticeRoomScreen(),
              2 => ProgressScreen(
                onOpenDaily: () => setState(() => _tab = 0),
                describeEntry: _describe,
              ),
              _ => _SettingsList(
                openProfile: () => _open(
                  Scaffold(
                    appBar: AppBar(),
                    body: const ProfileSettingsScreen(),
                  ),
                ),
                openOnboarding: () => _open(
                  GuestOnboardingScreen(
                    onDone: () => Navigator.of(context).pop(),
                  ),
                ),
                openRecordings: () => _open(const RecordingsScreen()),
              ),
            },
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (tab) => setState(() => _tab = tab),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.rocket_launch_outlined),
            selectedIcon: const Icon(Icons.rocket_launch),
            label: l10n.appTabJourney,
          ),
          NavigationDestination(
            icon: const Icon(Icons.forum_outlined),
            selectedIcon: const Icon(Icons.forum),
            label: l10n.appTabCoach,
          ),
          NavigationDestination(
            icon: const Icon(Icons.insights_outlined),
            selectedIcon: const Icon(Icons.insights),
            label: l10n.appTabProgress,
          ),
          NavigationDestination(
            icon: const Icon(Icons.tune_outlined),
            selectedIcon: const Icon(Icons.tune),
            label: l10n.appTabSettings,
          ),
        ],
      ),
    );
  }
}

class _JourneyList extends ConsumerWidget {
  const _JourneyList({required this.onOpenExercise});

  final void Function(JourneyExercise, JourneyLevel) onOpenExercise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(journeyProgressProvider);
    return progress.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(child: Text(context.l10n.commonErrorTitle)),
      data: (journey) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (final galaxy in journey.catalog.galaxies) ...[
            Text(
              context.localized(galaxy.title),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            for (final level in galaxy.levels)
              ExpansionTile(
                enabled: journey.of(level).isPlayable,
                title: Text(context.localized(level.title)),
                subtitle: Text(context.l10n.commonLevelNumber(level.number)),
                children: [
                  for (final exercise in level.exercises)
                    ListTile(
                      title: Text(context.localized(exercise.title)),
                      trailing: Text(context.l10n.commonXp(exercise.xp)),
                      onTap: () => onOpenExercise(exercise, level),
                    ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}

class _SettingsList extends ConsumerWidget {
  const _SettingsList({
    required this.openProfile,
    required this.openOnboarding,
    required this.openRecordings,
  });

  final VoidCallback openProfile;
  final VoidCallback openOnboarding;
  final VoidCallback openRecordings;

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
          onTap: openProfile,
          title: Text(l10n.appTabSettings),
        ),
        ListTile(
          leading: const Icon(Icons.flag_outlined),
          onTap: openOnboarding,
          title: Text(l10n.appTabJourney),
        ),
        ListTile(
          leading: const Icon(Icons.mic_none),
          onTap: openRecordings,
          title: Text(l10n.appTabProgress),
        ),
      ],
    );
  }
}
