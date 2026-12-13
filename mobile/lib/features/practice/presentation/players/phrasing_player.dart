import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import '../../domain/exercise_run.dart';
import 'pending_player.dart';

class PhrasingPlayer extends StatelessWidget {
  const PhrasingPlayer({super.key, required this.run, required this.spec});

  final ExerciseRun run;
  final PhrasingSpec spec;

  @override
  Widget build(BuildContext context) => PendingPlayer(run: run);
}
