import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/features/auth/auth.dart';
import 'package:soz_pratik/features/engagement/presentation/achievement_celebration.dart';
import 'package:soz_pratik/features/intake/application/intake_launch.dart';
import 'package:soz_pratik/features/intake/presentation/intake_screen.dart';
import 'package:soz_pratik/features/coach/coach.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/practice/practice.dart';
import 'package:soz_pratik/features/progress/progress.dart';
import 'package:soz_pratik/features/settings/settings.dart';

/// Width from which the shell switches from a bottom bar to a side rail.
const double shellWideBreakpoint = 840;

/// Widest column the non-journey tabs use on large screens.
const double shellContentMaxWidth = 720;

enum ShellTab { journey, coach, progress, settings }

/// Four-destination app shell. Each tab is built on first visit and kept
/// alive afterwards, so the map keeps its scroll position and the coach its
/// conversation while the learner moves around.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  ShellTab _tab = ShellTab.journey;
  final _visited = <ShellTab>{ShellTab.journey};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!ref.read(intakeLaunchPendingProvider)) return;
      ref.read(intakeLaunchPendingProvider.notifier).consume();
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const IntakeScreen(initialView: IntakeView.flow),
        ),
      );
    });
  }

  void _select(ShellTab tab) => setState(() {
    _tab = tab;
    _visited.add(tab);
  });

  String _describe(BuildContext context, PracticeEntry entry) {
    final catalog = ref.read(journeyCatalogProvider).value;
    final exercise = catalog?.exercise(entry.activityId);
    if (exercise != null) return context.localized(exercise.title);
    return entry.legacyTitle ?? entry.activityId;
  }

  Widget _page(ShellTab tab) {
    if (!_visited.contains(tab)) return const SizedBox.shrink();
    return switch (tab) {
      ShellTab.journey => JourneyScreen(
        exercisePage: (exercise, level) =>
            ExerciseRunnerScreen(exercise: exercise, level: level),
      ),
      ShellTab.coach => const _ContentColumn(child: PracticeRoomScreen()),
      ShellTab.progress => _ContentColumn(
        child: ProgressScreen(
          onOpenDaily: () => _select(ShellTab.journey),
          describeEntry: _describe,
        ),
      ),
      ShellTab.settings => const _ContentColumn(child: SettingsScreen()),
    };
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(guestSessionProvider);
    final wide = MediaQuery.sizeOf(context).width >= shellWideBreakpoint;
    final body = AchievementCelebrationHost(
      child: IndexedStack(
        index: _tab.index,
        children: [for (final tab in ShellTab.values) _page(tab)],
      ),
    );
    final destinations = _Destinations(context.l10n);

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            SafeArea(
              child: NavigationRail(
                selectedIndex: _tab.index,
                onDestinationSelected: (i) => _select(ShellTab.values[i]),
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (final d in destinations.items)
                    NavigationRailDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.selectedIcon),
                      label: Text(d.label),
                    ),
                ],
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ],
        ),
      );
    }
    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab.index,
        onDestinationSelected: (i) => _select(ShellTab.values[i]),
        destinations: [
          for (final d in destinations.items)
            NavigationDestination(
              icon: Icon(d.icon),
              selectedIcon: Icon(d.selectedIcon),
              label: d.label,
            ),
        ],
      ),
    );
  }
}

class _Destination {
  const _Destination(this.icon, this.selectedIcon, this.label);

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

class _Destinations {
  _Destinations(AppLocalizations l10n)
    : items = [
        for (final tab in ShellTab.values)
          switch (tab) {
            ShellTab.journey => _Destination(
              Icons.rocket_launch_outlined,
              Icons.rocket_launch,
              l10n.appTabJourney,
            ),
            ShellTab.coach => _Destination(
              Icons.forum_outlined,
              Icons.forum,
              l10n.appTabCoach,
            ),
            ShellTab.progress => _Destination(
              Icons.insights_outlined,
              Icons.insights,
              l10n.appTabProgress,
            ),
            ShellTab.settings => _Destination(
              Icons.tune_outlined,
              Icons.tune,
              l10n.appTabSettings,
            ),
          },
      ];

  final List<_Destination> items;
}

/// Centres a light content tab in a readable column on wide screens.
class _ContentColumn extends StatelessWidget {
  const _ContentColumn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: shellContentMaxWidth),
        child: child,
      ),
    ),
  );
}
