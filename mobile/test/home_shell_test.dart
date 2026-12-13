import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/app/home_shell.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/features/auth/auth.dart';
import 'package:soz_pratik/features/coach/coach.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/journey/presentation/map/galaxy_banner.dart';
import 'package:soz_pratik/features/journey/presentation/map/planet_node.dart';
import 'package:soz_pratik/features/profile/profile.dart';
import 'package:soz_pratik/features/progress/progress.dart';
import 'package:soz_pratik/features/settings/settings.dart';

import 'support/journey_harness.dart';
import 'support/journey_map_fixture.dart';

Future<void> pumpShell(
  WidgetTester tester, {
  required Size size,
  Locale locale = trLocale,
  Map<String, int> counts = const {},
}) async {
  final database = LocalDatabase(NativeDatabase.memory());
  addTearDown(database.close);
  final catalog = mapFixtureCatalog(galaxies: [4, 4, 4]);
  await pumpWithProviders(
    tester,
    child: const HomeShell(),
    catalog: catalog,
    counts: counts,
    locale: locale,
    size: size,
    overrides: [
      localDatabaseProvider.overrideWithValue(database),
      guestSessionProvider.overrideWithValue(const AsyncData('guest-test')),
      adultProfileProvider.overrideWithValue(false),
    ],
  );
}

Future<void> tapTab(WidgetTester tester, String label) async {
  final bar = find.byType(NavigationBar);
  await tester.tap(
    find.descendant(
      of: bar.evaluate().isNotEmpty ? bar : find.byType(NavigationRail),
      matching: find.text(label),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  const phone = Size(390, 844);
  const wide = Size(1280, 800);

  group('phone layout', () {
    testWidgets('bottom bar with four labelled destinations (tr)', (
      tester,
    ) async {
      await pumpShell(tester, size: phone);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      for (final label in ['Yolculuk', 'Koç', 'İlerleme', 'Ayarlar']) {
        expect(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text(label),
          ),
          findsOneWidget,
        );
      }
      expect(find.byType(JourneyScreen), findsOneWidget);
    });

    testWidgets('English labels', (tester) async {
      await pumpShell(tester, size: phone, locale: enLocale);
      for (final label in ['Journey', 'Coach', 'Progress', 'Settings']) {
        expect(find.text(label), findsOneWidget);
      }
    });

    testWidgets('every destination opens its screen', (tester) async {
      await pumpShell(tester, size: phone, locale: enLocale);
      await tapTab(tester, 'Coach');
      expect(find.byType(PracticeRoomScreen), findsOneWidget);

      await tapTab(tester, 'Progress');
      expect(find.byType(ProgressScreen), findsOneWidget);

      await tapTab(tester, 'Settings');
      expect(find.byType(SettingsScreen), findsOneWidget);

      await tapTab(tester, 'Journey');
      expect(find.byType(JourneyScreen), findsOneWidget);
    });

    testWidgets('screens that were not visited are not built yet', (
      tester,
    ) async {
      await pumpShell(tester, size: phone);
      expect(
        find.byType(PracticeRoomScreen, skipOffstage: false),
        findsNothing,
      );
      expect(find.byType(ProgressScreen, skipOffstage: false), findsNothing);
      expect(find.byType(SettingsScreen, skipOffstage: false), findsNothing);
    });

    testWidgets('the map keeps its scroll position across tabs', (
      tester,
    ) async {
      final catalog = mapFixtureCatalog(galaxies: [4, 4, 4]);
      await pumpShell(
        tester,
        size: phone,
        counts: countsCompleting(catalog, 6),
      );
      final before = mapScrollOffset(tester);
      expect(before, greaterThan(500));

      await tapTab(tester, 'Ayarlar');
      expect(find.byType(SettingsScreen), findsOneWidget);
      await tapTab(tester, 'Yolculuk');
      expect(mapScrollOffset(tester), before);
    });

    testWidgets('the progress tab sends an empty history back to the map', (
      tester,
    ) async {
      await pumpShell(tester, size: phone);
      await tapTab(tester, 'İlerleme');
      await tester.tap(
        find.descendant(
          of: find.byType(ProgressScreen),
          matching: find.byType(FilledButton),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(JourneyScreen), findsOneWidget);
      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, ShellTab.journey.index);
    });
  });

  group('wide layout', () {
    testWidgets('a rail replaces the bottom bar', (tester) async {
      await pumpShell(tester, size: wide);
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      for (final label in ['Yolculuk', 'Koç', 'İlerleme', 'Ayarlar']) {
        expect(
          find.descendant(
            of: find.byType(NavigationRail),
            matching: find.text(label),
          ),
          findsOneWidget,
        );
      }
    });

    testWidgets('just below 840 px it is still a bottom bar', (tester) async {
      await pumpShell(tester, size: const Size(839, 800));
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
    });

    testWidgets('from 840 px it is a rail', (tester) async {
      await pumpShell(tester, size: const Size(840, 800));
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('rail navigation switches tabs', (tester) async {
      await pumpShell(tester, size: wide, locale: enLocale);
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.text('Coach'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PracticeRoomScreen), findsOneWidget);
      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.selectedIndex, ShellTab.coach.index);
    });

    testWidgets('the map stays in a readable column, backdrop fills', (
      tester,
    ) async {
      await pumpShell(tester, size: wide);
      final node = tester.getRect(find.byType(PlanetNode).first);
      final screen = tester.getRect(find.byType(JourneyScreen));
      expect(screen.width, greaterThan(1000));
      expect(node.width, lessThan(200));
      final column = tester.getRect(find.byType(GalaxyBanner).first);
      expect(column.width, lessThanOrEqualTo(560));
      expect(column.center.dx, closeTo(screen.center.dx, 1));
    });

    testWidgets('other tabs are limited to a readable width', (tester) async {
      await pumpShell(tester, size: wide, locale: enLocale);
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.text('Progress'),
        ),
      );
      await tester.pumpAndSettle();
      final width = tester.getSize(find.byType(ProgressScreen)).width;
      expect(width, lessThanOrEqualTo(shellContentMaxWidth));
    });
  });

  group('small phones', () {
    testWidgets('360 px at 1.3x text keeps the shell overflow-free', (
      tester,
    ) async {
      await pumpWithProviders(
        tester,
        child: const HomeShell(),
        catalog: mapFixtureCatalog(),
        size: const Size(360, 640),
        textScale: 1.3,
        overrides: [
          guestSessionProvider.overrideWithValue(const AsyncData('g')),
        ],
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(NavigationBar), findsOneWidget);
    });
  });
}
