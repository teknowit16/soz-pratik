import 'package:soz_pratik/features/coach/domain/coach_safety.dart';

/// Same crisis check the coach uses, so a note typed in the intake never
/// reaches the model and the person still sees emergency resources.
bool intakeTextHasRisk(String text) => detectCoachCrisis(text);

bool intakeAnyRisk(Iterable<String> texts) => texts.any(intakeTextHasRisk);
