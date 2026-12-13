import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';

import '../domain/user_model.dart';
import 'profile_state.dart';

extension AgeGroupLabel on AgeGroup {
  String label(AppLocalizations l10n) => switch (this) {
    AgeGroup.adult => l10n.profileAgeAdult,
    AgeGroup.minor => l10n.profileAgeMinor,
  };
}

extension PracticeGoalLabel on PracticeGoal {
  String label(AppLocalizations l10n) => switch (this) {
    PracticeGoal.phone => l10n.profileGoalPhone,
    PracticeGoal.work => l10n.profileGoalWork,
    PracticeGoal.daily => l10n.profileGoalDaily,
  };

  String description(AppLocalizations l10n) => switch (this) {
    PracticeGoal.phone => l10n.profileGoalPhoneHint,
    PracticeGoal.work => l10n.profileGoalWorkHint,
    PracticeGoal.daily => l10n.profileGoalDailyHint,
  };

  IconData get icon => switch (this) {
    PracticeGoal.phone => Icons.phone_in_talk_rounded,
    PracticeGoal.work => Icons.work_rounded,
    PracticeGoal.daily => Icons.local_cafe_rounded,
  };
}

extension DisplayNameErrorMessage on DisplayNameError {
  String message(AppLocalizations l10n) => switch (this) {
    DisplayNameError.empty => l10n.profileNameEmpty,
    DisplayNameError.tooLong => l10n.profileNameTooLong(maxDisplayNameLength),
  };
}
