import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/journey/presentation/celebration/level_celebration.dart';
import 'package:soz_pratik/features/journey/presentation/map/journey_focus.dart';
import 'package:soz_pratik/features/journey/presentation/map/map_geometry.dart';

import 'support/journey_map_fixture.dart';

void main() {
  group('MapGeometry', () {
    test('amplitude keeps every node box inside narrow and wide columns', () {
      for (final width in [320.0, 360.0, 412.0, 600.0, 1200.0]) {
        final geometry = MapGeometry(width: width);
        expect(geometry.amplitude, lessThanOrEqualTo(geometry.maxAmplitude));
        for (var i = 0; i < 30; i++) {
          final left = geometry.centerX(i) - geometry.node.width / 2;
          final right = geometry.centerX(i) + geometry.node.width / 2;
          expect(left, greaterThanOrEqualTo(0), reason: 'width $width #$i');
          expect(right, lessThanOrEqualTo(width), reason: 'width $width #$i');
        }
      }
    });

    test('the path winds: neighbours never share a column', () {
      const geometry = MapGeometry(width: 412);
      for (var i = 0; i < 29; i++) {
        expect(geometry.centerX(i), isNot(geometry.centerX(i + 1)));
      }
      expect(geometry.centerX(0), 206);
      expect(geometry.centerX(2), 206 + geometry.amplitude);
      expect(geometry.centerX(6), 206 - geometry.amplitude);
    });

    test('a column too narrow to swing keeps planets centred', () {
      const geometry = MapGeometry(width: 150);
      expect(geometry.amplitude, 0);
      expect(geometry.centerX(3), 75);
    });

    test('larger text grows rows instead of overlapping labels', () {
      final regular = NodeMetrics.forText(scaledFontSize: 13);
      final scaled = NodeMetrics.forText(scaledFontSize: 13 * 1.3);
      expect(scaled.labelHeight, greaterThan(regular.labelHeight));
      expect(scaled.bubbleZone, greaterThanOrEqualTo(regular.bubbleZone));
      expect(
        scaled.rowHeight - regular.rowHeight,
        (scaled.labelHeight - regular.labelHeight) +
            (scaled.bubbleZone - regular.bubbleZone),
      );
      expect(regular.labelHeight, greaterThanOrEqualTo(13 * 1.25 * 2));
    });

    test('sections stack nodes one row apart and continue the swing', () {
      const geometry = MapGeometry(width: 412);
      final section = geometry.section(firstJourneyIndex: 5, levelCount: 3);
      final node = geometry.node;
      expect(section.height, geometry.sectionHeight(3));
      expect(
        section.nodeOrigin(1).dy - section.nodeOrigin(0).dy,
        node.rowHeight,
      );
      expect(section.planetCenter(0).dx, geometry.centerX(5));
      expect(section.planetCenter(2).dx, geometry.centerX(7));
      expect(
        section.planetCenter(0).dy,
        geometry.sectionPadding + node.planetTop + node.planetRadius,
      );
      final lastBottom = section.nodeOrigin(2).dy + node.height;
      expect(
        lastBottom + geometry.sectionPadding,
        closeTo(section.height, 1e-9),
      );
    });
  });

  group('orbit trail', () {
    test('dots are evenly spaced and start at the origin', () {
      const from = Offset(100, 0);
      const to = Offset(220, 180);
      final dots = dotsAlongCurve(from, to, 14);
      expect(dots.first, from);
      expect((dots.last - to).distance, lessThan(1));
      final gaps = [
        for (var i = 1; i < dots.length; i++) (dots[i] - dots[i - 1]).distance,
      ];
      final mean = gaps.reduce((a, b) => a + b) / gaps.length;
      expect(mean, closeTo(14, 1.5));
      for (final gap in gaps) {
        expect(gap, closeTo(mean, 2));
      }
    });

    test('a zero-length curve yields a single dot', () {
      expect(dotsAlongCurve(const Offset(5, 5), const Offset(5, 5), 10), [
        const Offset(5, 5),
      ]);
    });

    test('segments link entry, planets and exit without crossing planets', () {
      const geometry = MapGeometry(width: 412);
      final section = geometry.section(firstJourneyIndex: 0, levelCount: 4);
      final trail = section.trail();
      expect(trail, hasLength(5));
      for (final segment in trail) {
        expect(segment, isNotEmpty);
        for (final dot in segment) {
          for (var i = 0; i < 4; i++) {
            expect(
              (dot - section.planetCenter(i)).distance,
              greaterThanOrEqualTo(geometry.node.planetRadius),
            );
            expect(section.labelRect(i).contains(dot), isFalse);
          }
        }
      }
      expect(trail.first.first.dy, 0);
      expect(trail.last.last.dy, closeTo(section.height, 1));
    });

    test('an empty galaxy has no trail', () {
      const geometry = MapGeometry(width: 412);
      expect(
        geometry.section(firstJourneyIndex: 0, levelCount: 0).trail(),
        isEmpty,
      );
    });
  });

  group('JourneyFocus', () {
    final catalog = mapFixtureCatalog();

    test('targets the open level, then the last level once all are done', () {
      final fresh = JourneyProgress.compute(catalog, const {});
      expect(JourneyFocus.target(fresh), catalog.levels.first);
      final midway = JourneyProgress.compute(catalog, {
        ...countsCompleting(catalog, 3),
        'lv4-e0': 1,
      });
      expect(JourneyFocus.target(midway), catalog.level('lv4'));
      final done = JourneyProgress.compute(
        catalog,
        countsCompleting(catalog, catalog.levels.length),
      );
      expect(done.currentLevel, isNull);
      expect(JourneyFocus.target(done), catalog.levels.last);
    });

    test('reports which side an off-screen planet is on', () {
      expect(
        JourneyFocus.offscreen(
          itemTop: -200,
          itemBottom: -80,
          viewportHeight: 600,
        ),
        OffscreenDirection.above,
      );
      expect(
        JourneyFocus.offscreen(
          itemTop: 640,
          itemBottom: 760,
          viewportHeight: 600,
        ),
        OffscreenDirection.below,
      );
      expect(
        JourneyFocus.offscreen(
          itemTop: 560,
          itemBottom: 680,
          viewportHeight: 600,
        ),
        isNull,
      );
      expect(
        JourneyFocus.offscreen(
          itemTop: -100,
          itemBottom: 30,
          viewportHeight: 600,
        ),
        isNull,
      );
    });

    test('knows the level that unlocks another and journey indices', () {
      final third = catalog.level('lv3')!;
      final fourth = catalog.level('lv4')!;
      expect(JourneyFocus.previousLevel(catalog, catalog.levels.first), isNull);
      expect(JourneyFocus.previousLevel(catalog, fourth), third);
      expect(JourneyFocus.journeyIndexOf(catalog, fourth), 3);
      expect(JourneyFocus.firstJourneyIndexOf(catalog.galaxies[1]), 3);
    });
  });

  group('LevelCelebration', () {
    final catalog = mapFixtureCatalog();
    final lv1 = catalog.level('lv1')!;
    final lv3 = catalog.level('lv3')!;

    JourneyProgress progress(Map<String, int> counts) =>
        JourneyProgress.compute(catalog, counts);

    test('finishing the last exercise celebrates and unlocks the next', () {
      final celebration = LevelCelebration.between(
        progress({'lv1-e0': 1}),
        progress({'lv1-e0': 1, 'lv1-e1': 1}),
        level: lv1,
        xpGained: 10,
      );
      expect(celebration, isNotNull);
      expect(celebration!.isFirstCompletion, isTrue);
      expect(celebration.starsBefore, 0);
      expect(celebration.starsAfter, 1);
      expect(celebration.xpGained, 10);
      expect(celebration.unlockedLevel, catalog.level('lv2'));
      expect(celebration.unlockedGalaxy, isNull);
      expect(celebration.focusLevel, catalog.level('lv2'));
      expect(celebration.journeyCompleted, isFalse);
    });

    test('a partial run or a replay without a new star stays quiet', () {
      expect(
        LevelCelebration.between(
          progress(const {}),
          progress({'lv1-e0': 1}),
          level: lv1,
        ),
        isNull,
      );
      final once = countsCompleting(catalog, 1);
      expect(
        LevelCelebration.between(
          progress(once),
          progress({...once, 'lv1-e0': 2}),
          level: lv1,
        ),
        isNull,
      );
    });

    test('a full replay earns a star without unlocking anything new', () {
      final once = countsCompleting(catalog, 1);
      final celebration = LevelCelebration.between(
        progress({...once, 'lv1-e0': 2}),
        progress(countsCompleting(catalog, 1, passes: 2)),
        level: lv1,
        xpGained: 10,
      );
      expect(celebration!.isFirstCompletion, isFalse);
      expect(celebration.starsBefore, 1);
      expect(celebration.starsAfter, 2);
      expect(celebration.unlockedLevel, isNull);
      expect(celebration.focusLevel, lv1);
    });

    test('the last level of a galaxy opens the next galaxy', () {
      final before = {...countsCompleting(catalog, 2), 'lv3-e0': 1};
      final celebration = LevelCelebration.between(
        progress(before),
        progress(countsCompleting(catalog, 3)),
        level: lv3,
      );
      expect(celebration!.unlockedLevel, catalog.level('lv4'));
      expect(celebration.unlockedGalaxy, catalog.galaxies[1]);
    });

    test('the final level completes the journey', () {
      final all = countsCompleting(catalog, catalog.levels.length);
      final last = catalog.levels.last;
      final celebration = LevelCelebration.between(
        progress({...all, last.exercises.last.id: 0}),
        progress(all),
        level: last,
        xpGained: -5,
      );
      expect(celebration!.journeyCompleted, isTrue);
      expect(celebration.unlockedLevel, isNull);
      expect(celebration.xpGained, 0);
    });
  });
}
