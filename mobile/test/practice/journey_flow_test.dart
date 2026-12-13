import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/journey/presentation/map/planet_node.dart';
import 'package:soz_pratik/features/practice/practice.dart';

import '../support/journey_harness.dart' as harness;
import '../support/journey_map_fixture.dart';
import 'support.dart';

Widget _runner(JourneyExercise exercise, JourneyLevel level) =>
    ExerciseRunnerScreen(exercise: exercise, level: level);

void main() {
  for (final locale in [trLocale, enLocale]) {
    testWidgets(
      'journey map → level sheet → runner → progress saved (${locale.languageCode})',
      (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        final handle = await harness.pumpJourney(
          tester,
          catalog: mapFixtureCatalog(),
          locale: locale,
          exercisePage: _runner,
        );
        final planet = find.byWidgetPredicate(
          (w) => w is PlanetNode && w.progress.level.number == 1,
        );
        await tester.ensureVisible(planet);
        await tester.tap(planet);
        await tester.pumpAndSettle();
        await tapKey(tester, 'level-sheet-cta');
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('runner-start')), findsOneWidget);
        await tapKey(tester, 'runner-start');
        await tester.pumpAndSettle();

        await tapKey(tester, 'learn-next-card');
        await tester.pumpAndSettle();
        await tapKey(tester, 'learn-next-card');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Right (${locale.languageCode})'));
        await tester.pump();
        await tapKey(tester, 'learn-quiz-action');
        await tester.pumpAndSettle();
        await tapKey(tester, 'learn-quiz-action');
        await tester.pumpAndSettle();
        await tapKey(tester, 'learn-finish');
        await tester.pumpAndSettle();

        expect(handle.repository.progress.entries, hasLength(1));
        expect(handle.repository.progress.entries.single.activityId, 'lv1-e0');

        await tapKey(tester, 'runner-continue');
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('runner-start')), findsNothing);
        expect(find.byType(PlanetNode), findsWidgets);
      },
    );
  }
}
