import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';

import '../../domain/exercise_run.dart';

/// Minimal player used until a kind has its dedicated experience: lists the
/// instructions and lets the user mark the exercise done.
class PendingPlayer extends StatelessWidget {
  const PendingPlayer({super.key, required this.run});

  final ExerciseRun run;

  @override
  Widget build(BuildContext context) {
    final exercise = run.exercise;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        for (final (index, step) in exercise.instructions.indexed)
          ListTile(
            leading: CircleAvatar(child: Text('${index + 1}')),
            title: Text(context.localized(step)),
          ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: run.finish,
          child: Text(context.l10n.commonFinish),
        ),
      ],
    );
  }
}
