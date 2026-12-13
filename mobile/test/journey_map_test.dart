import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/journey/presentation/map/galaxy_banner.dart';
import 'package:soz_pratik/features/journey/presentation/map/planet_node.dart';

import 'support/journey_harness.dart';
import 'support/journey_map_fixture.dart';

Finder planet(int number) => find.byWidgetPredicate(
  (w) => w is PlanetNode && w.progress.level.number == number,
);

Finder bubble(String text) =>
    find.descendant(of: find.byType(PlanetNode), matching: find.text(text));

final jumpButton = find.byKey(const ValueKey('journey-jump-to-current'));

void main() {
  const tall = Size(420, 2600);

  group('states on the map', () {
    testWidgets('fresh journey: first planet open, the rest locked (tr)', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpJourney(tester, size: tall);

      expect(find.byType(PlanetNode), findsNWidgets(5));
      expect(bubble('Başla'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          RegExp(r'^Seviye 1, Level 1 \(tr\), başlamaya hazır\. Buradasın$'),
        ),
        findsOneWidget,
      );
      for (final n in [2, 3, 4, 5]) {
        expect(
          find.bySemanticsLabel(
            RegExp('^Seviye $n, Level $n \\(tr\\), kilitli\$'),
          ),
          findsOneWidget,
        );
      }
      expect(
        find.descendant(
          of: find.byType(PlanetNode),
          matching: find.byIcon(Icons.lock_rounded),
        ),
        findsNWidgets(4),
      );
      expect(find.text('Seviye 3 tamamlanınca açılır'), findsOneWidget);
      expect(find.text('Galaksi 1'), findsOneWidget);
      expect(find.text('Galaksi 2'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('fresh journey in English', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpJourney(tester, size: tall, locale: enLocale);
      expect(bubble('Start'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          RegExp(r'^Level 1, Level 1 \(en\), ready to start\. You are here$'),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp(r'^Level 2, Level 2 \(en\), locked$')),
        findsOneWidget,
      );
      expect(find.text('Complete level 3 to unlock'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('completed, in-progress and locked planets differ', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final catalog = mapFixtureCatalog();
      await pumpJourney(
        tester,
        catalog: catalog,
        size: tall,
        counts: {...countsCompleting(catalog, 1, passes: 2), 'lv2-e0': 1},
      );
      expect(
        find.bySemanticsLabel(
          RegExp(r'^Seviye 1, .*tamamlandı, 3 yıldızdan 2 tanesi kazanıldı$'),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          RegExp(r'^Seviye 2, .*devam ediyor, 2 egzersizden 1 tanesi'),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp(r'^Seviye 3, .*kilitli$')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: planet(1),
          matching: find.byIcon(Icons.check_rounded),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: planet(1), matching: find.byType(StarRow)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: planet(2), matching: find.byType(ProgressRing)),
        findsOneWidget,
      );
      expect(bubble('Devam'), findsOneWidget);
      expect(
        find.descendant(
          of: planet(3),
          matching: find.byIcon(Icons.lock_rounded),
        ),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('a finished galaxy shows its badge; the next one opens', (
      tester,
    ) async {
      final catalog = mapFixtureCatalog();
      await pumpJourney(
        tester,
        catalog: catalog,
        size: tall,
        counts: countsCompleting(catalog, 3),
      );
      expect(find.text('Galaksi tamamlandı'), findsOneWidget);
      expect(find.text('Seviye 3 tamamlanınca açılır'), findsNothing);
      final banners = tester.widgetList<GalaxyBanner>(
        find.byType(GalaxyBanner),
      );
      expect(banners, hasLength(2));
      expect(bubble('Başla'), findsOneWidget);
    });

    testWidgets('finishing everything marks the finish line', (tester) async {
      final catalog = mapFixtureCatalog();
      await pumpJourney(
        tester,
        catalog: catalog,
        size: tall,
        counts: countsCompleting(catalog, 5),
      );
      expect(find.text('Yolculuğu tamamladın!'), findsOneWidget);
      expect(find.text('Son durak: tüm gezegenleri tamamla'), findsNothing);
    });
  });

  group('header', () {
    testWidgets('shows streak, XP and the weekly goal', (tester) async {
      final semantics = tester.ensureSemantics();
      final catalog = mapFixtureCatalog();
      await pumpJourney(
        tester,
        catalog: catalog,
        size: tall,
        counts: countsCompleting(catalog, 1),
      );
      // Two exercises, 10 XP each, 3 minutes each, practised "today".
      expect(find.text('1'), findsWidgets);
      expect(find.text('20 XP'), findsOneWidget);
      expect(find.text('6/70 dk'), findsOneWidget);
      expect(find.bySemanticsLabel('1 günlük seri'), findsOneWidget);
      expect(find.bySemanticsLabel('Toplam 20 XP'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          'Haftalık hedef: 70 dakikanın 6 dakikası tamamlandı',
        ),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('English wording and a zero streak', (tester) async {
      await pumpJourney(tester, size: tall, locale: enLocale);
      expect(find.text('0 XP'), findsOneWidget);
      expect(find.text('0/70 min'), findsOneWidget);
      expect(find.text('0'), findsWidgets);
    });
  });

  group('interaction', () {
    testWidgets('tapping a planet opens its sheet', (tester) async {
      await pumpJourney(tester);
      await tester.ensureVisible(planet(1));
      await tester.tap(planet(1));
      await tester.pumpAndSettle();
      expect(find.text('Level 1 (tr)'), findsWidgets);
      expect(find.text('Seviyeye başla'), findsOneWidget);
      expect(find.text('Egzersizler'), findsOneWidget);
    });

    testWidgets('a locked planet explains why instead of listing exercises', (
      tester,
    ) async {
      await pumpJourney(tester, locale: enLocale);
      await tester.ensureVisible(planet(3));
      await tester.tap(planet(3));
      await tester.pumpAndSettle();
      expect(find.text('This planet is still locked'), findsOneWidget);
      expect(find.textContaining('once you complete level 2'), findsOneWidget);
      expect(find.text('Exercises'), findsNothing);
      expect(find.byKey(const ValueKey('level-sheet-cta')), findsNothing);
    });

    testWidgets('the CTA opens the runner on the first unfinished exercise', (
      tester,
    ) async {
      final catalog = mapFixtureCatalog();
      await pumpJourney(
        tester,
        catalog: catalog,
        counts: {'lv1-e0': 1},
        locale: enLocale,
      );
      await tester.ensureVisible(planet(1));
      await tester.tap(planet(1));
      await tester.pumpAndSettle();
      expect(find.text('Start next exercise'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('level-sheet-cta')));
      await tester.pumpAndSettle();
      expect(find.text('runner:lv1-e1'), findsOneWidget);
    });

    testWidgets('an exercise row opens that exercise', (tester) async {
      await pumpJourney(tester);
      await tester.ensureVisible(planet(1));
      await tester.tap(planet(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('guided (tr)'));
      await tester.pumpAndSettle();
      expect(find.text('runner:lv1-e1'), findsOneWidget);
    });

    testWidgets('dismissing the sheet starts nothing', (tester) async {
      await pumpJourney(tester);
      await tester.ensureVisible(planet(1));
      await tester.tap(planet(1));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('level-sheet-cta')), findsNothing);
      expect(find.textContaining('runner:'), findsNothing);
    });
  });

  group('scrolling', () {
    testWidgets('opens on the current planet and offers a way back', (
      tester,
    ) async {
      final catalog = mapFixtureCatalog(galaxies: [4, 4, 4]);
      await pumpJourney(
        tester,
        catalog: catalog,
        counts: countsCompleting(catalog, 9),
      );
      expect(mapScrollOffset(tester), greaterThan(1500));
      expect(jumpButton, findsNothing);
      final rect = tester.getRect(planet(10));
      expect(rect.center.dy, inInclusiveRange(150, 760));

      await tester.drag(find.byType(Scrollable).first, const Offset(0, 4000));
      await tester.pumpAndSettle();
      expect(mapScrollOffset(tester), 0);
      expect(jumpButton, findsOneWidget);
      expect(find.text('Kaldığın yere git'), findsOneWidget);
      expect(find.byIcon(Icons.keyboard_arrow_down_rounded), findsOneWidget);

      await tester.tap(jumpButton);
      await tester.pumpAndSettle();
      expect(mapScrollOffset(tester), greaterThan(1500));
      expect(jumpButton, findsNothing);
    });

    testWidgets('the jump arrow points up when the planet is above', (
      tester,
    ) async {
      final catalog = mapFixtureCatalog(galaxies: [4, 4, 4]);
      await pumpJourney(tester, catalog: catalog, locale: enLocale);
      expect(mapScrollOffset(tester), 0);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -6000));
      await tester.pumpAndSettle();
      expect(jumpButton, findsOneWidget);
      expect(find.byIcon(Icons.keyboard_arrow_up_rounded), findsOneWidget);
      expect(find.text('Back to my planet'), findsOneWidget);
    });

    testWidgets('a fresh journey starts at the top of the first galaxy', (
      tester,
    ) async {
      await pumpJourney(tester);
      expect(mapScrollOffset(tester), 0);
      expect(find.text('Keşif'), findsNothing);
      expect(find.text('Galaksi 1'), findsOneWidget);
    });
  });

  group('celebration', () {
    testWidgets('finishing the last exercise celebrates and flies on', (
      tester,
    ) async {
      final catalog = mapFixtureCatalog(galaxies: [3, 3]);
      await pumpJourney(
        tester,
        catalog: catalog,
        counts: {...countsCompleting(catalog, 1), 'lv2-e0': 1},
      );
      await tester.ensureVisible(planet(2));
      await tester.tap(planet(2));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('level-sheet-cta')));
      await tester.pumpAndSettle();
      expect(find.text('runner:lv2-e1'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('runner-finish')));
      await tester.pumpAndSettle();
      expect(find.text('Gezegen tamamlandı!'), findsOneWidget);
      expect(find.text('+10 XP'), findsOneWidget);
      expect(find.text('Yeni gezegen açıldı'), findsOneWidget);
      expect(find.text('Seviye 3 · Level 3 (tr)'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('celebration-continue')));
      await tester.pumpAndSettle();
      expect(find.text('Gezegen tamamlandı!'), findsNothing);
      expect(find.text('Sıradaki gezegene uç'), findsNothing);
      expect(bubble('Başla'), findsOneWidget);
    });

    testWidgets('a run that leaves the level unfinished stays quiet', (
      tester,
    ) async {
      await pumpJourney(tester);
      await tester.ensureVisible(planet(1));
      await tester.tap(planet(1));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('level-sheet-cta')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('runner-finish')));
      await tester.pumpAndSettle();
      expect(find.text('Gezegen tamamlandı!'), findsNothing);
      expect(find.byKey(const ValueKey('level-sheet-cta')), findsNothing);
      expect(bubble('Devam'), findsOneWidget);
    });

    testWidgets('a replay that earns a star is celebrated', (tester) async {
      final catalog = mapFixtureCatalog(galaxies: [2]);
      await pumpJourney(
        tester,
        catalog: catalog,
        locale: enLocale,
        counts: {...countsCompleting(catalog, 2), 'lv1-e0': 2},
      );
      await tester.ensureVisible(planet(1));
      await tester.tap(planet(1));
      await tester.pumpAndSettle();
      expect(find.text('Play the level again'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('level-sheet-cta')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('runner-finish')));
      await tester.pumpAndSettle();
      expect(find.text('You earned a new star!'), findsOneWidget);
      expect(find.text('Planet complete!'), findsNothing);
      expect(find.text('Fly to the next planet'), findsNothing);
    });
  });

  group('async states', () {
    testWidgets('loading', (tester) async {
      final never = Completer<JourneyCatalog>();
      await pumpJourney(
        tester,
        useFixtureCatalog: false,
        overrides: [journeyCatalogProvider.overrideWith((ref) => never.future)],
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(LoadingView), findsOneWidget);
      expect(find.byType(PlanetNode), findsNothing);
    });

    testWidgets('error offers a retry that reloads the catalog', (
      tester,
    ) async {
      var attempts = 0;
      final catalog = mapFixtureCatalog();
      await pumpJourney(
        tester,
        useFixtureCatalog: false,
        overrides: [
          journeyCatalogProvider.overrideWith((ref) async {
            if (attempts++ == 0) throw StateError('boom');
            return catalog;
          }),
        ],
        locale: enLocale,
      );
      expect(find.text("The map couldn't load"), findsOneWidget);
      expect(find.byType(PlanetNode), findsNothing);

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(find.byType(PlanetNode), findsWidgets);
      expect(find.text("The map couldn't load"), findsNothing);
    });

    testWidgets('an empty curriculum shows an empty state', (tester) async {
      await pumpJourney(
        tester,
        catalog: JourneyCatalog(galaxies: const [], sources: const {}),
      );
      expect(find.text('Henüz gezegen yok'), findsOneWidget);
    });
  });

  group('motion', () {
    testWidgets('the current planet pulses unless motion is reduced', (
      tester,
    ) async {
      await pumpJourney(tester, reduceMotion: false, settle: false);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.binding.transientCallbackCount, greaterThan(0));
    });

    testWidgets('reduced motion leaves nothing running', (tester) async {
      await pumpJourney(tester, reduceMotion: true);
      expect(tester.binding.transientCallbackCount, 0);
    });
  });

  group('layout and accessibility', () {
    for (final locale in [trLocale, enLocale]) {
      testWidgets('${locale.languageCode}: 360 px at 1.3x text, long titles', (
        tester,
      ) async {
        final catalog = mapFixtureCatalog(
          title: (n) => 'Çok uzun bir seviye adı örneği numara $n kelimeler',
        );
        await pumpJourney(
          tester,
          catalog: catalog,
          locale: locale,
          size: const Size(360, 740),
          textScale: 1.3,
          counts: {...countsCompleting(catalog, 1), 'lv2-e0': 1},
        );
        expect(tester.takeException(), isNull);
        for (final node in tester.widgetList<PlanetNode>(
          find.byType(PlanetNode),
        )) {
          expect(node.metrics.width, lessThanOrEqualTo(360));
        }
        for (var n = 1; n <= 5; n++) {
          await tester.ensureVisible(planet(n));
          await tester.pump();
          expect(tester.takeException(), isNull);
        }
      });
    }

    testWidgets('planets and the jump button meet tap-target guidelines', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final catalog = mapFixtureCatalog(galaxies: [4, 4]);
      await pumpJourney(
        tester,
        catalog: catalog,
        counts: countsCompleting(catalog, 5),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });

    testWidgets('planets are keyboard reachable', (tester) async {
      await pumpJourney(tester, size: tall);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus;
      expect(focused, isNotNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
    });
  });
}
