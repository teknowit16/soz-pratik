import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/journey/domain/exercise_spec.dart';

import '../domain/achievements.dart';
import '../domain/ranks.dart';
import '../domain/weekly_recap.dart';

String rankName(AppLocalizations l10n, ExplorerRank rank) => switch (rank) {
  ExplorerRank.stardust => l10n.engagementRankStardust,
  ExplorerRank.observer => l10n.engagementRankObserver,
  ExplorerRank.scout => l10n.engagementRankScout,
  ExplorerRank.wayfinder => l10n.engagementRankWayfinder,
  ExplorerRank.pilot => l10n.engagementRankPilot,
  ExplorerRank.captain => l10n.engagementRankCaptain,
  ExplorerRank.explorer => l10n.engagementRankExplorer,
  ExplorerRank.voyager => l10n.engagementRankVoyager,
  ExplorerRank.constellation => l10n.engagementRankConstellation,
  ExplorerRank.lightyear => l10n.engagementRankLightyear,
};

String achievementTitle(AppLocalizations l10n, AchievementId id) =>
    switch (id) {
      AchievementId.firstSession => l10n.engagementBadgeFirstSessionTitle,
      AchievementId.firstRecording => l10n.engagementBadgeFirstRecordingTitle,
      AchievementId.firstRealWorld => l10n.engagementBadgeFirstRealWorldTitle,
      AchievementId.weekStreak => l10n.engagementBadgeWeekStreakTitle,
      AchievementId.monthStreak => l10n.engagementBadgeMonthStreakTitle,
      AchievementId.firstGalaxy => l10n.engagementBadgeFirstGalaxyTitle,
      AchievementId.threeGalaxies => l10n.engagementBadgeThreeGalaxiesTitle,
      AchievementId.halfwayJourney => l10n.engagementBadgeHalfwayJourneyTitle,
      AchievementId.firstCoach => l10n.engagementBadgeFirstCoachTitle,
      AchievementId.firstThought => l10n.engagementBadgeFirstThoughtTitle,
      AchievementId.voluntaryReps => l10n.engagementBadgeVoluntaryRepsTitle,
      AchievementId.tenSessions => l10n.engagementBadgeTenSessionsTitle,
      AchievementId.hourOfPractice => l10n.engagementBadgeHourOfPracticeTitle,
      AchievementId.comeback => l10n.engagementBadgeComebackTitle,
      AchievementId.threeStars => l10n.engagementBadgeThreeStarsTitle,
    };

String achievementBody(AppLocalizations l10n, AchievementId id) => switch (id) {
  AchievementId.firstSession => l10n.engagementBadgeFirstSessionBody,
  AchievementId.firstRecording => l10n.engagementBadgeFirstRecordingBody,
  AchievementId.firstRealWorld => l10n.engagementBadgeFirstRealWorldBody,
  AchievementId.weekStreak => l10n.engagementBadgeWeekStreakBody,
  AchievementId.monthStreak => l10n.engagementBadgeMonthStreakBody,
  AchievementId.firstGalaxy => l10n.engagementBadgeFirstGalaxyBody,
  AchievementId.threeGalaxies => l10n.engagementBadgeThreeGalaxiesBody,
  AchievementId.halfwayJourney => l10n.engagementBadgeHalfwayJourneyBody,
  AchievementId.firstCoach => l10n.engagementBadgeFirstCoachBody,
  AchievementId.firstThought => l10n.engagementBadgeFirstThoughtBody,
  AchievementId.voluntaryReps => l10n.engagementBadgeVoluntaryRepsBody,
  AchievementId.tenSessions => l10n.engagementBadgeTenSessionsBody,
  AchievementId.hourOfPractice => l10n.engagementBadgeHourOfPracticeBody,
  AchievementId.comeback => l10n.engagementBadgeComebackBody,
  AchievementId.threeStars => l10n.engagementBadgeThreeStarsBody,
};

IconData achievementIcon(AchievementId id) => switch (id) {
  AchievementId.firstSession => Icons.flag_rounded,
  AchievementId.firstRecording => Icons.mic_rounded,
  AchievementId.firstRealWorld => Icons.park_rounded,
  AchievementId.weekStreak => Icons.local_fire_department_rounded,
  AchievementId.monthStreak => Icons.wb_twilight_rounded,
  AchievementId.firstGalaxy => Icons.public_rounded,
  AchievementId.threeGalaxies => Icons.auto_awesome_rounded,
  AchievementId.halfwayJourney => Icons.route_rounded,
  AchievementId.firstCoach => Icons.forum_rounded,
  AchievementId.firstThought => Icons.psychology_alt_rounded,
  AchievementId.voluntaryReps => Icons.record_voice_over_rounded,
  AchievementId.tenSessions => Icons.repeat_rounded,
  AchievementId.hourOfPractice => Icons.hourglass_bottom_rounded,
  AchievementId.comeback => Icons.favorite_rounded,
  AchievementId.threeStars => Icons.star_rounded,
};

Color achievementColor(AchievementId id) {
  const colors = [
    SozPalette.violet,
    SozPalette.teal,
    SozPalette.coral,
    SozPalette.orange,
    SozPalette.sky,
    SozPalette.pink,
    SozPalette.success,
    SozPalette.warning,
  ];
  return colors[id.index % colors.length];
}

String recapSuggestionText(AppLocalizations l10n, RecapSuggestion suggestion) =>
    switch (suggestion) {
      RecapSuggestion.openWeek => l10n.engagementRecapOpen,
      RecapSuggestion.feltEasier => l10n.engagementRecapEasier,
      RecapSuggestion.feltHarder => l10n.engagementRecapHarder,
      RecapSuggestion.goalReached => l10n.engagementRecapGoal,
      RecapSuggestion.tryCoach => l10n.engagementRecapCoach,
      RecapSuggestion.steady => l10n.engagementRecapSteady,
    };

String coachScenarioName(AppLocalizations l10n, RoleplayScenario scenario) =>
    switch (scenario) {
      RoleplayScenario.cafe => l10n.coachScenarioCafeTitle,
      RoleplayScenario.phone => l10n.coachScenarioPhoneTitle,
      RoleplayScenario.interview => l10n.coachScenarioInterviewTitle,
      RoleplayScenario.introduction => l10n.coachScenarioIntroductionTitle,
      RoleplayScenario.directions => l10n.coachScenarioDirectionsTitle,
      RoleplayScenario.presentation => l10n.coachScenarioPresentationTitle,
      RoleplayScenario.doctor => l10n.coachScenarioDoctorTitle,
      RoleplayScenario.smallTalk => l10n.coachScenarioSmallTalkTitle,
      RoleplayScenario.shopping => l10n.coachScenarioShoppingTitle,
      RoleplayScenario.complaint => l10n.coachScenarioComplaintTitle,
    };
