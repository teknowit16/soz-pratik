import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import '../domain/video_pose.dart';

String videoTechniqueLabel(
  AppLocalizations l10n,
  VideoTechnique technique,
) => switch (technique) {
  VideoTechnique.breathFlow => l10n.practiceVideoTechniqueBreathFlow,
  VideoTechnique.easyOnset => l10n.practiceVideoTechniqueEasyOnset,
  VideoTechnique.lightContact => l10n.practiceVideoTechniqueLightContact,
  VideoTechnique.continuousPhonation =>
    l10n.practiceVideoTechniqueContinuousPhonation,
  VideoTechnique.prolongedSpeech => l10n.practiceVideoTechniqueProlongedSpeech,
  VideoTechnique.pausing => l10n.practiceVideoTechniquePausing,
  VideoTechnique.identification => l10n.practiceVideoTechniqueIdentification,
  VideoTechnique.voluntaryStuttering =>
    l10n.practiceVideoTechniqueVoluntaryStuttering,
  VideoTechnique.cancellation => l10n.practiceVideoTechniqueCancellation,
  VideoTechnique.pullOut => l10n.practiceVideoTechniquePullOut,
  VideoTechnique.preparatorySet => l10n.practiceVideoTechniquePreparatorySet,
  VideoTechnique.eyeContact => l10n.practiceVideoTechniqueEyeContact,
  VideoTechnique.selfDisclosure => l10n.practiceVideoTechniqueSelfDisclosure,
};

String videoActionLabel(AppLocalizations l10n, VideoAction action) =>
    switch (action) {
      VideoAction.inhale => l10n.practiceVideoActionInhale,
      VideoAction.exhale => l10n.practiceVideoActionExhale,
      VideoAction.hum => l10n.practiceVideoActionHum,
      VideoAction.voiceOn => l10n.practiceVideoActionVoiceOn,
      VideoAction.softStart => l10n.practiceVideoActionSoftStart,
      VideoAction.lightTouch => l10n.practiceVideoActionLightTouch,
      VideoAction.stretch => l10n.practiceVideoActionStretch,
      VideoAction.link => l10n.practiceVideoActionLink,
      VideoAction.pause => l10n.practiceVideoActionPause,
      VideoAction.tense => l10n.practiceVideoActionTense,
      VideoAction.freeze => l10n.practiceVideoActionFreeze,
      VideoAction.release => l10n.practiceVideoActionRelease,
      VideoAction.slide => l10n.practiceVideoActionSlide,
      VideoAction.repeat => l10n.practiceVideoActionRepeat,
      VideoAction.speak => l10n.practiceVideoActionSpeak,
      VideoAction.smile => l10n.practiceVideoActionSmile,
      VideoAction.look => l10n.practiceVideoActionLook,
    };

IconData videoActionIcon(VideoAction action) => switch (action) {
  VideoAction.inhale => Icons.air_rounded,
  VideoAction.exhale => Icons.cloud_outlined,
  VideoAction.hum => Icons.music_note_rounded,
  VideoAction.voiceOn => Icons.volume_up_rounded,
  VideoAction.softStart => Icons.spa_rounded,
  VideoAction.lightTouch => Icons.touch_app_rounded,
  VideoAction.stretch => Icons.open_in_full_rounded,
  VideoAction.link => Icons.link_rounded,
  VideoAction.pause => Icons.pause_circle_rounded,
  VideoAction.tense => Icons.compress_rounded,
  VideoAction.freeze => Icons.ac_unit_rounded,
  VideoAction.release => Icons.lock_open_rounded,
  VideoAction.slide => Icons.trending_down_rounded,
  VideoAction.repeat => Icons.repeat_rounded,
  VideoAction.speak => Icons.record_voice_over_rounded,
  VideoAction.smile => Icons.sentiment_satisfied_alt_rounded,
  VideoAction.look => Icons.visibility_rounded,
};

Color videoActionColor(VideoAction action) => switch (groupOf(action)) {
  VideoActionGroup.breath => SozPalette.sky,
  VideoActionGroup.voice => SozPalette.violet,
  VideoActionGroup.contact => SozPalette.pink,
  VideoActionGroup.pause => SozPalette.teal,
  VideoActionGroup.tension => SozPalette.danger,
  VideoActionGroup.release => SozPalette.mint,
  VideoActionGroup.face => SozPalette.orange,
};

/// `m:ss` for a playback position.
String formatClock(Duration time) {
  final seconds = time.inSeconds;
  final rest = (seconds % 60).toString().padLeft(2, '0');
  return '${seconds ~/ 60}:$rest';
}
