import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/progress/progress.dart';

import '../domain/exercise_run.dart';
import 'player_registry.dart';

/// Runs one exercise and records it. Pops `true` once progress is saved.
class ExerciseRunnerScreen extends ConsumerStatefulWidget {
  const ExerciseRunnerScreen({
    super.key,
    required this.exercise,
    required this.level,
  });

  final JourneyExercise exercise;
  final JourneyLevel level;

  @override
  ConsumerState<ExerciseRunnerScreen> createState() =>
      _ExerciseRunnerScreenState();
}

class _ExerciseRunnerScreenState extends ConsumerState<ExerciseRunnerScreen> {
  final _stopwatch = Stopwatch()..start();
  late final ExerciseRun _run = ExerciseRun(
    exercise: widget.exercise,
    level: widget.level,
    onFinished: _finish,
  );

  Future<void> _finish(ExerciseOutcome outcome) async {
    _stopwatch.stop();
    await ref
        .read(progressProvider.notifier)
        .recordExercise(
          exerciseId: widget.exercise.id,
          levelId: widget.level.id,
          xp: widget.exercise.xp,
          activeTime: _stopwatch.elapsed,
          selfRating: outcome.selfRating,
        );
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.localized(widget.exercise.title))),
    body: SafeArea(child: buildExercisePlayer(_run)),
  );
}
