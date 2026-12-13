import 'package:soz_pratik/core/l10n/localized_text.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import '../support/journey_fixture.dart';

/// The parsed spec of the fixture exercise for [kind].
T specOf<T extends ExerciseSpec>(ExerciseKind kind) =>
    fixtureExercise(kind).exercise.spec as T;

LocalizedText text(String value) => LocalizedText(tr: value, en: value);
