import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/journey/journey.dart';

/// 1 = easiest, 3 = hardest.
typedef CoachDifficulty = int;

/// Non-text presentation of a role-play scenario.
@immutable
final class CoachScenarioStyle {
  const CoachScenarioStyle({
    required this.icon,
    required this.palette,
    required this.difficulty,
  });

  final IconData icon;
  final PlanetPalette palette;
  final CoachDifficulty difficulty;
}

const coachScenarioStyles = <RoleplayScenario, CoachScenarioStyle>{
  RoleplayScenario.cafe: CoachScenarioStyle(
    icon: Icons.local_cafe_rounded,
    palette: PlanetPalette.orange,
    difficulty: 1,
  ),
  RoleplayScenario.phone: CoachScenarioStyle(
    icon: Icons.phone_in_talk_rounded,
    palette: PlanetPalette.sky,
    difficulty: 3,
  ),
  RoleplayScenario.interview: CoachScenarioStyle(
    icon: Icons.work_rounded,
    palette: PlanetPalette.violet,
    difficulty: 3,
  ),
  RoleplayScenario.introduction: CoachScenarioStyle(
    icon: Icons.waving_hand_rounded,
    palette: PlanetPalette.sun,
    difficulty: 1,
  ),
  RoleplayScenario.directions: CoachScenarioStyle(
    icon: Icons.near_me_rounded,
    palette: PlanetPalette.teal,
    difficulty: 1,
  ),
  RoleplayScenario.presentation: CoachScenarioStyle(
    icon: Icons.co_present_rounded,
    palette: PlanetPalette.coral,
    difficulty: 3,
  ),
  RoleplayScenario.doctor: CoachScenarioStyle(
    icon: Icons.medical_services_rounded,
    palette: PlanetPalette.mint,
    difficulty: 2,
  ),
  RoleplayScenario.smallTalk: CoachScenarioStyle(
    icon: Icons.forum_rounded,
    palette: PlanetPalette.pink,
    difficulty: 2,
  ),
  RoleplayScenario.shopping: CoachScenarioStyle(
    icon: Icons.shopping_bag_rounded,
    palette: PlanetPalette.lime,
    difficulty: 2,
  ),
  RoleplayScenario.complaint: CoachScenarioStyle(
    icon: Icons.support_agent_rounded,
    palette: PlanetPalette.coral,
    difficulty: 3,
  ),
};

const freeChatStyle = CoachScenarioStyle(
  icon: Icons.chat_bubble_rounded,
  palette: PlanetPalette.violet,
  difficulty: 1,
);

extension RoleplayScenarioStyle on RoleplayScenario {
  CoachScenarioStyle get style => coachScenarioStyles[this]!;
}

extension CoachScenarioTexts on AppLocalizations {
  String scenarioTitle(RoleplayScenario scenario) => switch (scenario) {
    RoleplayScenario.cafe => coachScenarioCafeTitle,
    RoleplayScenario.phone => coachScenarioPhoneTitle,
    RoleplayScenario.interview => coachScenarioInterviewTitle,
    RoleplayScenario.introduction => coachScenarioIntroductionTitle,
    RoleplayScenario.directions => coachScenarioDirectionsTitle,
    RoleplayScenario.presentation => coachScenarioPresentationTitle,
    RoleplayScenario.doctor => coachScenarioDoctorTitle,
    RoleplayScenario.smallTalk => coachScenarioSmallTalkTitle,
    RoleplayScenario.shopping => coachScenarioShoppingTitle,
    RoleplayScenario.complaint => coachScenarioComplaintTitle,
  };

  String scenarioBlurb(RoleplayScenario scenario) => switch (scenario) {
    RoleplayScenario.cafe => coachScenarioCafeBlurb,
    RoleplayScenario.phone => coachScenarioPhoneBlurb,
    RoleplayScenario.interview => coachScenarioInterviewBlurb,
    RoleplayScenario.introduction => coachScenarioIntroductionBlurb,
    RoleplayScenario.directions => coachScenarioDirectionsBlurb,
    RoleplayScenario.presentation => coachScenarioPresentationBlurb,
    RoleplayScenario.doctor => coachScenarioDoctorBlurb,
    RoleplayScenario.smallTalk => coachScenarioSmallTalkBlurb,
    RoleplayScenario.shopping => coachScenarioShoppingBlurb,
    RoleplayScenario.complaint => coachScenarioComplaintBlurb,
  };

  String scenarioPartner(RoleplayScenario scenario) => switch (scenario) {
    RoleplayScenario.cafe => coachScenarioCafePartner,
    RoleplayScenario.phone => coachScenarioPhonePartner,
    RoleplayScenario.interview => coachScenarioInterviewPartner,
    RoleplayScenario.introduction => coachScenarioIntroductionPartner,
    RoleplayScenario.directions => coachScenarioDirectionsPartner,
    RoleplayScenario.presentation => coachScenarioPresentationPartner,
    RoleplayScenario.doctor => coachScenarioDoctorPartner,
    RoleplayScenario.smallTalk => coachScenarioSmallTalkPartner,
    RoleplayScenario.shopping => coachScenarioShoppingPartner,
    RoleplayScenario.complaint => coachScenarioComplaintPartner,
  };

  String scenarioOpening(RoleplayScenario scenario) => switch (scenario) {
    RoleplayScenario.cafe => coachScenarioCafeOpening,
    RoleplayScenario.phone => coachScenarioPhoneOpening,
    RoleplayScenario.interview => coachScenarioInterviewOpening,
    RoleplayScenario.introduction => coachScenarioIntroductionOpening,
    RoleplayScenario.directions => coachScenarioDirectionsOpening,
    RoleplayScenario.presentation => coachScenarioPresentationOpening,
    RoleplayScenario.doctor => coachScenarioDoctorOpening,
    RoleplayScenario.smallTalk => coachScenarioSmallTalkOpening,
    RoleplayScenario.shopping => coachScenarioShoppingOpening,
    RoleplayScenario.complaint => coachScenarioComplaintOpening,
  };

  String scenarioGoal(RoleplayScenario scenario) => switch (scenario) {
    RoleplayScenario.cafe => coachScenarioCafeGoal,
    RoleplayScenario.phone => coachScenarioPhoneGoal,
    RoleplayScenario.interview => coachScenarioInterviewGoal,
    RoleplayScenario.introduction => coachScenarioIntroductionGoal,
    RoleplayScenario.directions => coachScenarioDirectionsGoal,
    RoleplayScenario.presentation => coachScenarioPresentationGoal,
    RoleplayScenario.doctor => coachScenarioDoctorGoal,
    RoleplayScenario.smallTalk => coachScenarioSmallTalkGoal,
    RoleplayScenario.shopping => coachScenarioShoppingGoal,
    RoleplayScenario.complaint => coachScenarioComplaintGoal,
  };

  /// Scripted partner replies, one per line.
  List<String> scenarioOfflineReplies(RoleplayScenario scenario) =>
      _lines(switch (scenario) {
        RoleplayScenario.cafe => coachOfflineCafe,
        RoleplayScenario.phone => coachOfflinePhone,
        RoleplayScenario.interview => coachOfflineInterview,
        RoleplayScenario.introduction => coachOfflineIntroduction,
        RoleplayScenario.directions => coachOfflineDirections,
        RoleplayScenario.presentation => coachOfflinePresentation,
        RoleplayScenario.doctor => coachOfflineDoctor,
        RoleplayScenario.smallTalk => coachOfflineSmallTalk,
        RoleplayScenario.shopping => coachOfflineShopping,
        RoleplayScenario.complaint => coachOfflineComplaint,
      });

  List<String> get freeChatOfflineReplies => _lines(coachOfflineFreeChat);

  List<String> get sceneOfflineQuestions => _lines(coachOfflineSceneQuestions);

  String difficultyLabel(CoachDifficulty level) => switch (level) {
    1 => coachDifficultyEasy,
    2 => coachDifficultyMedium,
    _ => coachDifficultyHard,
  };

  static List<String> _lines(String text) => [
    for (final line in text.split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  ];
}
