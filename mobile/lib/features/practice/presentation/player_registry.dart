import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import '../domain/exercise_run.dart';
import 'players/learn_player.dart';
import 'players/self_rating_player.dart';
import 'players/breathing_player.dart';
import 'players/guided_player.dart';
import 'players/onset_player.dart';
import 'players/pacing_player.dart';
import 'players/phrasing_player.dart';
import 'players/reading_player.dart';
import 'players/picture_player.dart';
import 'players/video_model_player.dart';
import 'players/technique_player.dart';
import 'players/ladder_player.dart';
import 'players/thought_record_player.dart';
import 'players/roleplay_player.dart';

/// Maps each exercise kind to its player. The switch is exhaustive over the
/// sealed [ExerciseSpec], so a new kind cannot ship without a player.
Widget buildExercisePlayer(ExerciseRun run) => switch (run.exercise.spec) {
  final LearnSpec spec => LearnPlayer(run: run, spec: spec),
  final SelfRatingSpec spec => SelfRatingPlayer(run: run, spec: spec),
  final BreathingSpec spec => BreathingPlayer(run: run, spec: spec),
  final GuidedSpec spec => GuidedPlayer(run: run, spec: spec),
  final OnsetSpec spec => OnsetPlayer(run: run, spec: spec),
  final PacingSpec spec => PacingPlayer(run: run, spec: spec),
  final PhrasingSpec spec => PhrasingPlayer(run: run, spec: spec),
  final ReadingSpec spec => ReadingPlayer(run: run, spec: spec),
  final PictureSpec spec => PicturePlayer(run: run, spec: spec),
  final VideoSpec spec => VideoModelPlayer(run: run, spec: spec),
  final TechniqueSpec spec => TechniquePlayer(run: run, spec: spec),
  final LadderSpec spec => LadderPlayer(run: run, spec: spec),
  final ThoughtRecordSpec spec => ThoughtRecordPlayer(run: run, spec: spec),
  final RoleplaySpec spec => RoleplayPlayer(run: run, spec: spec),
};
