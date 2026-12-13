import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/journey/presentation/map/galaxy_banner.dart';
import 'package:soz_pratik/features/journey/presentation/map/planet_node.dart';

import 'support/journey_harness.dart';

/// Exercises the map against the bundled curriculum rather than fixtures.
void main() {
  Finder planet(int number) => find.byWidgetPredicate(
    (w) => w is PlanetNode && w.progress.level.number == number,
  );

  Future<JourneyCatalog> loadCatalog(WidgetTester tester) async {
    late JourneyCatalog catalog;
    await tester.runAsync(() async {
      catalog = await JourneyRepository(rootBundle).load();
    });
    return catalog;
  }

  testWidgets('every bundled planet has a known palette and style', (
    tester,
  ) async {
    final catalog = await loadCatalog(tester);
    expect(catalog.levels, hasLength(40));
    expect(catalog.galaxies, hasLength(8));
    for (final level in catalog.levels) {
      expect(
        PlanetPalette.byName(level.planet.palette),
        isNotNull,
        reason: 'level ${level.number}',
      );
    }
    for (final galaxy in catalog.galaxies) {
      expect(PlanetPalette.byName(galaxy.palette), isNotNull);
    }
    expect({
      for (final level in catalog.levels) level.planet.style,
    }, containsAll(PlanetStyle.values));
  });

  for (final locale in [trLocale, enLocale]) {
    testWidgets(
      '${locale.languageCode}: all bundled planets render at 360 px / 1.3x',
      (tester) async {
        final semantics = tester.ensureSemantics();
        final catalog = await loadCatalog(tester);
        await pumpJourney(
          tester,
          catalog: catalog,
          locale: locale,
          size: const Size(360, 780),
          textScale: 1.3,
        );
        expect(find.byType(PlanetNode), findsNWidgets(catalog.levels.length));
        expect(
          find.byType(GalaxyBanner),
          findsNWidgets(catalog.galaxies.length),
        );
        for (final level in catalog.levels) {
          await tester.ensureVisible(planet(level.number));
          await tester.pump();
        }
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        semantics.dispose();
      },
    );
  }

  testWidgets('a half-finished journey opens on the current planet', (
    tester,
  ) async {
    final catalog = await loadCatalog(tester);
    final counts = {
      for (final level in catalog.levels.take(17))
        for (final exercise in level.exercises) exercise.id: 1,
    };
    await pumpJourney(
      tester,
      catalog: catalog,
      counts: counts,
      locale: enLocale,
    );
    expect(mapScrollOffset(tester), greaterThan(3000));
    final rect = tester.getRect(planet(18));
    expect(rect.center.dy, inInclusiveRange(100, 780));
    expect(find.text('Start'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a completed journey shows the finish line', (tester) async {
    final catalog = await loadCatalog(tester);
    final counts = {for (final exercise in catalog.exercises) exercise.id: 3};
    await pumpJourney(
      tester,
      catalog: catalog,
      counts: counts,
      locale: trLocale,
      size: const Size(420, 900),
    );
    expect(find.text('Yolculuğu tamamladın!'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
