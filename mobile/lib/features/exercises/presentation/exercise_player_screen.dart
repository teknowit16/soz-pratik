import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/curriculum/curriculum_catalog.dart';

import 'breathing_exercise_player.dart';
import 'exercise_widgets.dart';
import 'recorded_exercise_players.dart';

enum ExerciseExit { finished, nextLesson }

typedef ExerciseCompletion = ({String? nextLessonTitle});

class ExercisePlayerScreen extends StatefulWidget {
  const ExercisePlayerScreen({
    super.key,
    required this.exercise,
    this.lessonTitle,
    this.onCompleted,
  });

  final ExerciseModel exercise;
  final String? lessonTitle;
  final Future<ExerciseCompletion> Function()? onCompleted;

  @override
  State<ExercisePlayerScreen> createState() => _ExercisePlayerScreenState();
}

class _ExercisePlayerScreenState extends State<ExercisePlayerScreen> {
  bool _finished = false;
  bool _saving = false;
  bool _saveFailed = false;
  ExerciseCompletion? _completion;

  Future<void> _finish() async {
    if (_saving || !mounted) return;
    setState(() {
      _finished = true;
      _saving = _completion == null && widget.onCompleted != null;
      _saveFailed = false;
    });
    final save = widget.onCompleted;
    if (!_saving || save == null) return;
    try {
      final completion = await save();
      if (mounted) setState(() => _completion = completion);
    } on Object {
      if (mounted) setState(() => _saveFailed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _onPracticeEnd() => unawaited(_finish());

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercise;
    if (_finished) {
      final nextLessonTitle = _completion?.nextLessonTitle;
      return _ExerciseSummary(
        exercise: exercise,
        nextLessonTitle: nextLessonTitle,
        saving: _saving,
        saveFailed: _saveFailed,
        onRetrySave: _onPracticeEnd,
        onRepeat: () => setState(() => _finished = false),
      );
    }

    return switch (exercise.parameters) {
      final BreathingParameters parameters => BreathingExercisePlayer(
        title: widget.lessonTitle ?? exercise.title,
        exerciseTitle: exercise.title,
        parameters: parameters,
        onCompleted: _onPracticeEnd,
      ),
      final ReadingParameters parameters => ReadingExercisePlayer(
        exercise: exercise,
        parameters: parameters,
        onCompleted: _onPracticeEnd,
      ),
      final SpeechParameters parameters => SpeechExercisePlayer(
        exercise: exercise,
        parameters: parameters,
        onCompleted: _onPracticeEnd,
      ),
    };
  }
}

class _ExerciseSummary extends StatelessWidget {
  const _ExerciseSummary({
    required this.exercise,
    required this.nextLessonTitle,
    required this.saving,
    required this.saveFailed,
    required this.onRetrySave,
    required this.onRepeat,
  });

  final ExerciseModel exercise;
  final String? nextLessonTitle;
  final bool saving;
  final bool saveFailed;
  final VoidCallback onRetrySave;
  final VoidCallback onRepeat;

  @override
  Widget build(BuildContext context) {
    final parameters = exercise.parameters;
    final next = nextLessonTitle;
    return PopScope(
      canPop: !saving,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                children: [
                  ExerciseHeader(
                    title: 'Egzersiz özeti',
                    onClose: () {
                      if (!saving) {
                        Navigator.of(context).pop(ExerciseExit.finished);
                      }
                    },
                  ),
                  const SizedBox(height: 23),
                  AspectRatio(
                    aspectRatio: 1.55,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: SozColors.mint,
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: const CustomPaint(
                        painter: BreathDialPainter(light: true),
                        child: Center(
                          child: CircleAvatar(
                            backgroundColor: SozColors.green,
                            radius: 31,
                            child: Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Center(child: ExerciseKicker('PRATİK TAMAMLANDI')),
                  const SizedBox(height: 8),
                  Text(
                    'Bir adım daha.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    switch (exercise.type) {
                      ExerciseType.breathing => 'Nefes pratiğini tamamladın. Kendi hızında devam edebilirsin.',
                      ExerciseType.reading => 'Sesli okumayı tamamladın. Kendi hızında devam edebilirsin.',
                      ExerciseType.speech => 'Konuşma pratiğini tamamladın. Kendi hızında devam edebilirsin.',
                    },
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: SozColors.muted,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ExerciseTile(
                    exercise: exercise,
                    completed: true,
                    detail: parameters is BreathingParameters
                        ? '${parameters.rounds} / ${parameters.rounds} tur tamamlandı'
                        : 'Pratik tamamlandı',
                  ),
                  if (next != null || saveFailed) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: SozColors.sand,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            saveFailed
                                ? Icons.info_outline
                                : Icons.map_outlined,
                            color: SozColors.green,
                            size: 20,
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  saveFailed
                                      ? 'İlerleme kaydedilemedi'
                                      : 'Sıradaki ders açıldı',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: SozColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  next ?? 'Egzersizi tekrarlamadan yeniden kaydedebilirsin.',
                                  style: const TextStyle(
                                    color: SozColors.muted,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: ExerciseFooter(
          children: [
            if (saving)
              const Center(child: CircularProgressIndicator())
            else if (saveFailed)
              FilledButton.icon(
                onPressed: onRetrySave,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Yeniden kaydet'),
              )
            else ...[
              FilledButton.icon(
                onPressed: () => Navigator.of(context).pop(
                  next == null
                      ? ExerciseExit.finished
                      : ExerciseExit.nextLesson,
                ),
                icon: Icon(
                  next == null
                      ? Icons.check_rounded
                      : Icons.arrow_forward_rounded,
                ),
                label: Text(next == null ? 'Bitir' : 'Sonraki derse geç'),
              ),
              OutlinedButton.icon(
                onPressed: onRepeat,
                style: OutlinedButton.styleFrom(backgroundColor: Colors.white),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Tekrar et'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
