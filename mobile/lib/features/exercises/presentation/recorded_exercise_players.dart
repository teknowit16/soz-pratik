import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/assessment/assessment.dart';
import 'package:soz_pratik/features/curriculum/curriculum_catalog.dart';

import 'breathing_exercise_player.dart' show ExerciseFooter;
import 'exercise_widgets.dart';

class ReadingExercisePlayer extends StatelessWidget {
  const ReadingExercisePlayer({
    super.key,
    required this.exercise,
    required this.parameters,
    required this.onCompleted,
  });

  final ExerciseModel exercise;
  final ReadingParameters parameters;
  final VoidCallback onCompleted;

  @override
  Widget build(BuildContext context) => _RecordedExercisePlayer(
    exercise: exercise,
    kicker: 'SESLİ OKUMA',
    promptTitle: 'Okuma metni',
    prompt: parameters.text,
    onCompleted: onCompleted,
  );
}

class SpeechExercisePlayer extends StatelessWidget {
  const SpeechExercisePlayer({
    super.key,
    required this.exercise,
    required this.parameters,
    required this.onCompleted,
  });

  final ExerciseModel exercise;
  final SpeechParameters parameters;
  final VoidCallback onCompleted;

  @override
  Widget build(BuildContext context) => _RecordedExercisePlayer(
    exercise: exercise,
    kicker: 'KONUŞMA PRATİĞİ',
    promptTitle: 'Konuşma yönergesi',
    prompt: parameters.prompt,
    onCompleted: onCompleted,
  );
}

class _RecordedExercisePlayer extends StatefulWidget {
  const _RecordedExercisePlayer({
    required this.exercise,
    required this.kicker,
    required this.promptTitle,
    required this.prompt,
    required this.onCompleted,
  });

  final ExerciseModel exercise;
  final String kicker;
  final String promptTitle;
  final String prompt;
  final VoidCallback onCompleted;

  @override
  State<_RecordedExercisePlayer> createState() =>
      _RecordedExercisePlayerState();
}

class _RecordedExercisePlayerState extends State<_RecordedExercisePlayer> {
  bool _isOpening = false;

  Future<void> _record() async {
    if (_isOpening) return;
    setState(() => _isOpening = true);
    var completed = false;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (recorderContext) => RecorderScreen(
          exerciseTitle: widget.exercise.title,
          onCompleted: () {
            completed = true;
            // Some recorders report completion with their result route on top.
            // In that case, leave the result visible until the user returns.
            if (recorderContext.mounted &&
                ModalRoute.isCurrentOf(recorderContext) == true) {
              Navigator.of(recorderContext).pop();
            }
          },
        ),
      ),
    );
    if (!mounted) return;
    setState(() => _isOpening = false);
    if (completed) widget.onCompleted();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              ExerciseHeader(
                title: 'Egzersiz',
                onClose: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(height: 24),
              ExerciseKicker(widget.kicker),
              const SizedBox(height: 6),
              Text(
                widget.exercise.title,
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 8),
              Text(
                widget.exercise.description,
                style: const TextStyle(
                  color: SozColors.muted,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: SozColors.deep,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      Icon(widget.exercise.type.icon, color: SozColors.mint),
                      Text(
                        widget.promptTitle,
                        style: const TextStyle(
                          color: SozColors.mint,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        widget.prompt,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Hazır olduğunda kayıt ekranına geçebilirsin. '
                'Mikrofon bu ekranda kapalı.',
                style: TextStyle(color: SozColors.muted, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: ExerciseFooter(
      children: [
        FilledButton.icon(
          onPressed: _isOpening ? null : _record,
          icon: const Icon(Icons.mic_none_rounded),
          label: const Text('Kayıt ekranına geç'),
        ),
      ],
    ),
  );
}
