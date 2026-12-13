import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import '../../domain/exercise_run.dart';
import 'pending_player.dart';

class ThoughtRecordPlayer extends StatelessWidget {
  const ThoughtRecordPlayer({super.key, required this.run, required this.spec});

  final ExerciseRun run;
  final ThoughtRecordSpec spec;

  @override
  Widget build(BuildContext context) => PendingPlayer(run: run);
}
