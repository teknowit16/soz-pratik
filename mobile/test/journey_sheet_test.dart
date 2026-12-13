import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/journey/presentation/celebration/celebration_overlay.dart';
import 'package:soz_pratik/features/journey/presentation/celebration/level_celebration.dart';
import 'package:soz_pratik/features/journey/presentation/journey_labels.dart';
import 'package:soz_pratik/features/journey/presentation/sheet/level_plan.dart';
import 'package:soz_pratik/features/journey/presentation/sheet/level_sheet.dart';

import 'support/journey_harness.dart';
import 'support/journey_map_fixture.dart';

void main() {
  final catalog = mapFixtureCatalog(exercisesPerLevel: 3);
  final lv1 = catalog.level('lv1')!;

  LevelProgress progressOf(Map<String, int> counts, JourneyLevel level) =>
      JourneyProgress.compute(catalog, counts).of(level);

  group('LevelPlan', () {
    test('starts at the first exercise of a fresh level', () {
      final plan = LevelPlan.of(progressOf(const {}, lv1), const {})!;
      expect(plan.action, LevelAction.start);
      expect(plan.exercise.id, 'lv1-e0');
    });

    test('continues with the first exercise not done yet', () {
      final counts = {'lv1-e0': 1, 'lv1-e2': 4};
      final plan = LevelPlan.of(progressOf(counts, lv1), counts)!;
      expect(plan.action, LevelAction.continueLevel);
      expect(plan.exercise.id, 'lv1-e1');
    });

    test('replays the least-repeated exercise of a finished level', () {
      final counts = {'lv1-e0': 2, 'lv1-e1': 1, 'lv1-e2': 2};
      final plan = LevelPlan.of(progressOf(counts, lv1), counts)!;
      expect(plan.action, LevelAction.replay);
      expect(plan.exercise.id, 'lv1-e1');
    });

    test('replay starts at the first exercise when all are even', () {
      final counts = {for (final e in lv1.exercises) e.id: 1};
      final plan = LevelPlan.of(progressOf(counts, lv1), counts)!;
      expect(plan.action, LevelAction.replay);
      expect(plan.exercise.id, 'lv1-e0');
    });

    test('a locked level has no plan', () {
      final lv2 = catalog.level('lv2')!;
      expect(LevelPlan.of(progressOf(const {}, lv2), const {}), isNull);
    });
  });

  group('exercise kinds', () {
    test('every kind has an icon, a colour and a label in both locales', () {
      for (final kind in ExerciseKind.values) {
        final style = kindStyle(kind);
        expect(style.icon, isNotNull);
        expect(style.foreground, isNot(style.background));
      }
      final icons = {for (final k in ExerciseKind.values) kindStyle(k).icon};
      expect(icons, hasLength(ExerciseKind.values.length));
    });
  });

  Future<void> pumpSheet(
    WidgetTester tester,
    LevelProgress progress, {
    Map<String, int> counts = const {},
    Locale locale = trLocale,
    double textScale = 1,
    Size size = const Size(390, 844),
  }) => pumpWithProviders(
    tester,
    catalog: catalog,
    counts: counts,
    locale: locale,
    textScale: textScale,
    size: size,
    child: LevelSheet(progress: progress),
  );

  group('LevelSheet', () {
    testWidgets('lists exercises with kind, minutes, XP and completions (tr)', (
      tester,
    ) async {
      final counts = {'lv1-e0': 2};
      await pumpSheet(tester, progressOf(counts, lv1), counts: counts);
      expect(find.text('Seviye 1'), findsOneWidget);
      expect(find.text('Level 1 (tr)'), findsOneWidget);
      expect(find.text('Summary 1 (tr)'), findsOneWidget);
      expect(find.text('6 dk'), findsOneWidget);
      expect(find.text('30 XP'), findsOneWidget);
      expect(find.text('1/3 tamamlandı'), findsOneWidget);
      expect(find.text('2 kez'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(find.byIcon(Icons.menu_book_rounded), findsNWidgets(2));
      expect(find.byIcon(Icons.self_improvement_rounded), findsOneWidget);
      expect(find.text('Bilgi · 2 dk · 10 XP'), findsNWidgets(2));
      expect(find.text('Sıradaki egzersize başla'), findsOneWidget);
      expect(find.textContaining('Sıradaki: guided'), findsOneWidget);
    });

    testWidgets('English wording and a start CTA', (tester) async {
      await pumpSheet(tester, progressOf(const {}, lv1), locale: enLocale);
      expect(find.text('Level 1'), findsOneWidget);
      expect(find.text('Start level'), findsOneWidget);
      expect(find.text('Exercises'), findsOneWidget);
      expect(find.text('0 of 3 done'), findsOneWidget);
      expect(find.text('Learn · 2 min · 10 XP'), findsNWidgets(2));
    });

    testWidgets('a finished level shows stars and how to earn more', (
      tester,
    ) async {
      final counts = countsCompleting(catalog, 1);
      await pumpSheet(
        tester,
        progressOf(counts, lv1),
        counts: counts,
        locale: enLocale,
      );
      expect(find.text('Play the level again'), findsOneWidget);
      expect(
        find.textContaining('earns another star (up to 3)'),
        findsOneWidget,
      );
      expect(find.textContaining('Next up'), findsNothing);
    });

    testWidgets('a level with every star congratulates instead', (
      tester,
    ) async {
      final counts = countsCompleting(catalog, 1, passes: 3);
      await pumpSheet(tester, progressOf(counts, lv1), counts: counts);
      expect(find.textContaining('Tüm yıldızları topladın'), findsOneWidget);
    });

    testWidgets('a locked level explains the unlock rule', (tester) async {
      final lv3 = catalog.level('lv3')!;
      await pumpSheet(tester, progressOf(const {}, lv3));
      expect(find.text('Bu gezegen henüz kilitli'), findsOneWidget);
      expect(find.textContaining('Seviye 2 tamamlanınca'), findsOneWidget);
      expect(find.text('Egzersizler'), findsNothing);
      expect(find.byKey(const ValueKey('level-sheet-cta')), findsNothing);
    });

    for (final locale in [trLocale, enLocale]) {
      testWidgets('${locale.languageCode}: 360 px at 1.3x text fits', (
        tester,
      ) async {
        final counts = {'lv1-e0': 1};
        await pumpSheet(
          tester,
          progressOf(counts, lv1),
          counts: counts,
          locale: locale,
          textScale: 1.3,
          size: const Size(360, 700),
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('CelebrationOverlay', () {
    LevelCelebration celebration({
      int before = 0,
      int after = 1,
      bool galaxy = false,
      bool unlocks = true,
      bool done = false,
    }) {
      final level = catalog.level(galaxy ? 'lv3' : 'lv1')!;
      final next = catalog.level(galaxy ? 'lv4' : 'lv2')!;
      return LevelCelebration(
        level: level,
        starsBefore: before,
        starsAfter: after,
        xpGained: 15,
        unlockedLevel: unlocks ? next : null,
        unlockedGalaxy: galaxy ? catalog.galaxies[1] : null,
        journeyCompleted: done,
      );
    }

    Future<void> pumpOverlay(
      WidgetTester tester,
      LevelCelebration celebration, {
      Locale locale = trLocale,
      bool reduceMotion = true,
    }) => pumpWithProviders(
      tester,
      catalog: catalog,
      locale: locale,
      reduceMotion: reduceMotion,
      settle: false,
      child: CelebrationOverlay(celebration: celebration),
    );

    testWidgets('first completion with the next planet unlocked (tr)', (
      tester,
    ) async {
      await pumpOverlay(tester, celebration());
      expect(find.text('Gezegen tamamlandı!'), findsOneWidget);
      expect(find.text('+15 XP'), findsOneWidget);
      expect(find.text('Yeni gezegen açıldı'), findsOneWidget);
      expect(find.text('Seviye 2 · Level 2 (tr)'), findsOneWidget);
      expect(find.text('Sıradaki gezegene uç'), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(1));
    });

    testWidgets('a new galaxy is named', (tester) async {
      await pumpOverlay(tester, celebration(galaxy: true), locale: enLocale);
      expect(find.text('New galaxy unlocked: Galaxy 2 (en)'), findsOneWidget);
    });

    testWidgets('all three stars get their own headline', (tester) async {
      await pumpOverlay(
        tester,
        celebration(before: 2, after: 3, unlocks: false),
      );
      expect(find.text('Üç yıldızın hepsi senin!'), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(3));
      expect(find.text('Devam et'), findsOneWidget);
      expect(find.text('Yeni gezegen açıldı'), findsNothing);
    });

    testWidgets('completing the journey says so', (tester) async {
      await pumpOverlay(
        tester,
        celebration(unlocks: false, done: true),
        locale: enLocale,
      );
      expect(
        find.textContaining('You finished the whole journey'),
        findsOneWidget,
      );
      expect(find.text('Continue'), findsOneWidget);
    });

    testWidgets('with motion on it animates in and then rests', (tester) async {
      await pumpOverlay(tester, celebration(), reduceMotion: false);
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.binding.transientCallbackCount, greaterThan(0));
      await tester.pumpAndSettle();
      expect(find.text('Gezegen tamamlandı!'), findsOneWidget);
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('the summary is read as a live heading', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpOverlay(tester, celebration());
      final node = tester.getSemantics(find.text('Gezegen tamamlandı!'));
      expect(node.flagsCollection.isHeader, isTrue);
      expect(node.flagsCollection.isLiveRegion, isTrue);
      expect(find.bySemanticsLabel('3 yıldızdan 1 tanesi'), findsOneWidget);
      semantics.dispose();
    });
  });
}
