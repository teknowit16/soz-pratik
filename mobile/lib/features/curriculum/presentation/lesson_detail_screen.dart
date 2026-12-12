import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/exercises/exercises.dart';
import 'package:soz_pratik/features/progress/progress.dart';

import '../application/curriculum_provider.dart';
import '../domain/curriculum_models.dart';

class LessonDetailScreen extends ConsumerStatefulWidget {
  const LessonDetailScreen({super.key, required this.lesson});

  final LessonModel lesson;

  @override
  ConsumerState<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends ConsumerState<LessonDetailScreen> {
  final Set<String> _completedExercises = {};
  bool _loggedSession = false;
  bool _playerOpen = false;

  Future<void> _launch(
    ExerciseModel exercise,
    CurriculumSequence sequence,
  ) async {
    if (_playerOpen) return;
    setState(() => _playerOpen = true);
    final lesson = widget.lesson;
    final candidate = sequence.nextAfter(lesson.id)?.lesson;
    final completed =
        ref.read(progressProvider).value?.completedLessonIds ?? {};
    final afterCompletion = sequence.statuses({...completed, lesson.id});
    final next = afterCompletion[candidate?.id] == LessonStatus.locked
        ? null
        : candidate;
    final outcome = await Navigator.of(context).push<ExerciseExit>(
      MaterialPageRoute(
        builder: (_) => ExercisePlayerScreen(
          exercise: exercise,
          lessonTitle: lesson.title,
          onCompleted: () => _exerciseFinished(exercise, next),
        ),
      ),
    );
    if (!mounted) return;
    setState(() => _playerOpen = false);
    if (outcome == ExerciseExit.nextLesson && next != null) {
      Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute(builder: (_) => LessonDetailScreen(lesson: next)),
      );
    }
  }

  Future<ExerciseCompletion> _exerciseFinished(
    ExerciseModel exercise,
    LessonModel? next,
  ) async {
    final lesson = widget.lesson;
    final allDone = lesson.exercises.every(
      (item) => item.id == exercise.id || _completedExercises.contains(item.id),
    );
    if (allDone && !_loggedSession) {
      await ref
          .read(progressProvider.notifier)
          .completeLesson(
            lesson.id,
            title: lesson.title,
            minutes: lesson.minutes,
          );
      _loggedSession = true;
    }
    if (mounted) setState(() => _completedExercises.add(exercise.id));
    return (nextLessonTitle: allDone ? next?.title : null);
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final curriculum = ref.watch(curriculumProvider);
    final progress = ref.watch(progressProvider);
    final sequence = CurriculumSequence(curriculum.value ?? const []);
    final location = sequence.locate(lesson.id);
    final completedIds = progress.value?.completedLessonIds;
    final status = completedIds == null
        ? null
        : sequence.statuses(completedIds)[lesson.id];
    final isOpen =
        status == LessonStatus.completed || status == LessonStatus.available;
    final isLoadError = !isOpen && (curriculum.hasError || progress.hasError);
    final nextExercise =
        lesson.exercises
            .where((exercise) => !_completedExercises.contains(exercise.id))
            .firstOrNull ??
        lesson.exercises.firstOrNull;
    final firstExercise = lesson.exercises.firstOrNull;
    final breathing = firstExercise?.parameters;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              children: [
                ExerciseHeader(
                  title: 'Ders detayı',
                  back: true,
                  badge: location == null
                      ? null
                      : 'DERS ${_twoDigits(location.lessonNumber)} / ${_twoDigits(location.trackLessonCount)}',
                  onClose: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(height: 22),
                if (location != null) ...[
                  ExerciseKicker(
                    'SEVİYE ${location.level}  /  ${_turkishUppercase(location.unit.title)}',
                  ),
                  const SizedBox(height: 6),
                ],
                Text(
                  lesson.title,
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 7),
                Text(
                  lesson.description,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: SozColors.muted,
                  ),
                ),
                const SizedBox(height: 22),
                _FocusCard(lesson: lesson, exercise: firstExercise),
                const SizedBox(height: 20),
                Text(
                  lesson.exercises.length == 1 ? 'Egzersiz' : 'Egzersizler',
                  style: const TextStyle(
                    fontSize: 18,
                    color: SozColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 9),
                for (final (index, exercise) in lesson.exercises.indexed)
                  Padding(
                    padding: EdgeInsets.only(top: index == 0 ? 0 : 8),
                    child: ExerciseTile(
                      exercise: exercise,
                      completed: _completedExercises.contains(exercise.id),
                      onTap: isOpen && !_playerOpen
                          ? () => _launch(exercise, sequence)
                          : null,
                    ),
                  ),
                if (breathing is BreathingParameters) ...[
                  const SizedBox(height: 21),
                  BreathPhaseChips(parameters: breathing),
                  const SizedBox(height: 21),
                  const _Notice(
                    icon: Icons.info_outline,
                    message: 'Bu egzersiz mikrofon gerektirmez. Dilersen istediğin an ara verebilirsin.',
                  ),
                ],
                if (status == LessonStatus.locked) ...[
                  const SizedBox(height: 16),
                  const _Notice(
                    icon: Icons.lock_outline,
                    message: 'Bu derse geçmek için önceki dersi tamamla.',
                  ),
                ],
                if (isLoadError) ...[
                  const SizedBox(height: 16),
                  const _Notice(
                    icon: Icons.info_outline,
                    message: 'Ders ilerlemen yüklenemedi.',
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 14),
          child: Align(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 472),
              child: SizedBox(
                width: double.infinity,
                child: isLoadError
                    ? OutlinedButton(
                        onPressed: () {
                          if (curriculum.hasError) {
                            ref.invalidate(curriculumProvider);
                          }
                          if (progress.hasError) {
                            ref.invalidate(progressProvider);
                          }
                        },
                        child: const Text('Yeniden dene'),
                      )
                    : FilledButton.icon(
                        onPressed:
                            !isOpen || _playerOpen || nextExercise == null
                            ? null
                            : () => _launch(nextExercise, sequence),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 19),
                        label: const Text('Egzersize başla'),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _twoDigits(int number) => number.toString().padLeft(2, '0');
  static String _turkishUppercase(String text) =>
      text.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();
}

class _FocusCard extends StatelessWidget {
  const _FocusCard({required this.lesson, required this.exercise});

  final LessonModel lesson;
  final ExerciseModel? exercise;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(22),
    child: ColoredBox(
      color: SozColors.deep,
      child: Stack(
        children: [
          const Positioned(
            top: -21,
            right: -34,
            child: SizedBox.square(
              dimension: 160,
              child: CustomPaint(painter: _FocusRings()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    color: SozColors.green,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    exercise?.type.icon ?? Icons.auto_awesome_outlined,
                    size: 20,
                    color: SozColors.mint,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'DERSİN ODAĞI',
                  style: TextStyle(
                    color: SozColors.mint,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.35,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  lesson.focus,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 16,
                      color: SozColors.mint,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        'Yaklaşık ${lesson.minutes} dk',
                        style: const TextStyle(
                          color: SozColors.mint,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _FocusRings extends CustomPainter {
  const _FocusRings();

  @override
  void paint(Canvas canvas, Size size) {
    for (final (index, radius) in [
      16.0,
      29.0,
      42.0,
      55.0,
      68.0,
      81.0,
    ].indexed) {
      canvas.drawCircle(
        size.center(Offset.zero),
        radius,
        Paint()
          ..color = SozColors.mint.withValues(alpha: .42 - index * .045)
          ..style = PaintingStyle.stroke,
      );
    }
  }

  @override
  bool shouldRepaint(_FocusRings oldDelegate) => false;
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
    decoration: BoxDecoration(
      color: SozColors.sand,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        Icon(icon, size: 18, color: SozColors.error),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(
              color: SozColors.ink,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
      ],
    ),
  );
}
