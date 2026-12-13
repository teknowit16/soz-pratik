import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import 'support.dart';

const _ownedKinds = {
  ExerciseKind.learn,
  ExerciseKind.selfRating,
  ExerciseKind.breathing,
  ExerciseKind.guided,
  ExerciseKind.pacing,
  ExerciseKind.phrasing,
  ExerciseKind.video,
  ExerciseKind.ladder,
  ExerciseKind.thoughtRecord,
};

/// The first control a learner would press, so timed players really run.
const _primaryKeys = {
  ExerciseKind.learn: 'learn-next-card',
  ExerciseKind.breathing: 'breathing-start',
  ExerciseKind.pacing: 'pacing-toggle',
  ExerciseKind.phrasing: 'phrasing-toggle',
  ExerciseKind.video: 'video-toggle',
  ExerciseKind.thoughtRecord: 'thought-start',
};

void main() {
  final catalog = loadBundledCatalog();
  final owned = [
    for (final level in catalog.levels)
      for (final exercise in level.exercises)
        if (_ownedKinds.contains(exercise.kind)) (exercise, level),
  ];

  test('the bundled journey uses every player kind this feature owns', () {
    expect({for (final (exercise, _) in owned) exercise.kind}, _ownedKinds);
  });

  for (final (exercise, level) in owned) {
    for (final locale in [trLocale, enLocale]) {
      testWidgets('${exercise.id} (${exercise.kind.name}) renders in '
          '${locale.languageCode} at large text on a narrow screen', (
        tester,
      ) async {
        useNarrowScreen(tester);
        silenceHaptics(tester);
        await pumpPlayer(
          tester,
          exercise: exercise,
          level: level,
          locale: locale,
          textScale: 1.3,
        );
        await elapse(tester, const Duration(seconds: 1));
        expectNoFrameworkError(tester);

        final key = _primaryKeys[exercise.kind];
        if (key != null && find.byKey(ValueKey(key)).evaluate().isNotEmpty) {
          await tapKey(tester, key);
          await elapse(tester, const Duration(seconds: 6));
          expectNoFrameworkError(tester);
        }
      });
    }
  }
}
