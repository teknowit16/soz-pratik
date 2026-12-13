import 'package:soz_pratik/features/journey/domain/exercise_spec.dart';

import 'intake_ids.dart';

/// Coach scene for a hard situation. Reading aloud is a journey level, not a
/// scene, so it returns null.
RoleplayScenario? intakeScenarioFor(IntakeSituation situation) =>
    switch (situation) {
      IntakeSituation.phone => RoleplayScenario.phone,
      IntakeSituation.ordering => RoleplayScenario.cafe,
      IntakeSituation.shopping => RoleplayScenario.shopping,
      IntakeSituation.meetings ||
      IntakeSituation.presentations => RoleplayScenario.presentation,
      IntakeSituation.interviews => RoleplayScenario.interview,
      IntakeSituation.introductions ||
      IntakeSituation.ownName ||
      IntakeSituation.strangers => RoleplayScenario.introduction,
      IntakeSituation.authority => RoleplayScenario.doctor,
      IntakeSituation.family ||
      IntakeSituation.friends => RoleplayScenario.smallTalk,
      IntakeSituation.school => RoleplayScenario.directions,
      IntakeSituation.reading => null,
    };

/// Level to open for a situation that is not a coach scene.
int? intakeLevelForSituation(IntakeSituation situation) =>
    situation == IntakeSituation.reading ? 14 : null;
