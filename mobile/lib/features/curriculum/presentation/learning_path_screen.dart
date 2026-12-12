import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/exercises/exercises.dart';
import 'package:soz_pratik/features/progress/progress.dart';

import '../application/curriculum_provider.dart';
import '../domain/curriculum_models.dart';
import 'lesson_detail_screen.dart';

class LearningPathScreen extends ConsumerWidget {
  const LearningPathScreen({super.key, this.onLessonSelected});

  final ValueChanged<LessonModel>? onLessonSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final curriculum = ref.watch(curriculumProvider);
    final progress = ref.watch(progressProvider);
    final tracks = curriculum.value;
    final completedIds = progress.value?.completedLessonIds;
    final Widget contents;

    if (tracks != null && completedIds != null) {
      contents = _LearningPath(
        tracks: tracks,
        completedIds: completedIds,
        onLessonSelected:
            onLessonSelected ??
            (lesson) => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => LessonDetailScreen(lesson: lesson),
              ),
            ),
      );
    } else if (curriculum.hasError || progress.hasError) {
      contents = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              const Text('Öğrenme yolu yüklenemedi.'),
              OutlinedButton(
                onPressed: () {
                  if (curriculum.hasError) ref.invalidate(curriculumProvider);
                  if (progress.hasError) ref.invalidate(progressProvider);
                },
                child: const Text('Yeniden dene'),
              ),
            ],
          ),
        ),
      );
    } else {
      contents = const Center(child: CircularProgressIndicator());
    }

    return ColoredBox(
      color: SozColors.paper,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: contents,
          ),
        ),
      ),
    );
  }
}

class _LearningPath extends StatelessWidget {
  const _LearningPath({
    required this.tracks,
    required this.completedIds,
    required this.onLessonSelected,
  });

  final List<TrackModel> tracks;
  final Set<String> completedIds;
  final ValueChanged<LessonModel> onLessonSelected;

  @override
  Widget build(BuildContext context) {
    final sequence = CurriculumSequence(tracks);
    final statuses = sequence.statuses(completedIds);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 27, 24, 24),
      children: [
        const ExerciseKicker('MÜFREDAT'),
        const SizedBox(height: 7),
        Text('Öğrenme Yolu', style: Theme.of(context).textTheme.displaySmall),
        const SizedBox(height: 6),
        const Text(
          'Bir adım, bir alışkanlık.',
          style: TextStyle(color: SozColors.muted, fontSize: 15),
        ),
        const SizedBox(height: 20),
        for (final (index, track) in tracks.indexed) ...[
          _TrackSection(
            track: track,
            level: index + 1,
            previousTitle: index == 0 ? null : tracks[index - 1].title,
            statuses: statuses,
            onLessonSelected: onLessonSelected,
          ),
          const SizedBox(height: 24),
        ],
        Align(
          child: TextButton.icon(
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const ExerciseCatalogScreen()),
            ),
            icon: const Icon(Icons.grid_view_rounded, size: 17),
            label: const Text('Egzersiz kataloğu'),
          ),
        ),
      ],
    );
  }
}

class _TrackSection extends StatelessWidget {
  const _TrackSection({
    required this.track,
    required this.level,
    required this.previousTitle,
    required this.statuses,
    required this.onLessonSelected,
  });

  final TrackModel track;
  final int level;
  final String? previousTitle;
  final Map<String, LessonStatus> statuses;
  final ValueChanged<LessonModel> onLessonSelected;

  @override
  Widget build(BuildContext context) {
    final lessons = track.units.expand((unit) => unit.lessons).toList();
    final completed = lessons
        .where((lesson) => statuses[lesson.id] == LessonStatus.completed)
        .length;
    final locked = lessons.every(
      (lesson) => statuses[lesson.id] == LessonStatus.locked,
    );
    if (locked) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: SozColors.sand,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
          child: Row(
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: 18,
                color: SozColors.error,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Text(
                      'Seviye $level · ${track.title}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '${previousTitle ?? 'Önceki seviye'} bitince açılır.',
                      style: const TextStyle(
                        color: SozColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final levelLabel = level.toString().padLeft(2, '0');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
          decoration: BoxDecoration(
            color: SozColors.deep,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'SEVİYE $levelLabel',
                    style: const TextStyle(
                      color: SozColors.mint,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    '$completed / ${lessons.length} ders',
                    style: const TextStyle(color: SozColors.mint, fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                track.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: lessons.isEmpty ? 0 : completed / lessons.length,
                  minHeight: 6,
                  color: const Color(0xFFB9DABF),
                  backgroundColor: const Color(0xFF486B5E),
                  semanticsLabel: 'Tamamlanan dersler',
                ),
              ),
            ],
          ),
        ),
        for (final (index, unit) in track.units.indexed) ...[
          const SizedBox(height: 20),
          Row(
            children: [
              ExerciseKicker('${(index + 1).toString().padLeft(2, '0')} /'),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  unit.title,
                  style: const TextStyle(
                    color: SozColors.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Stack(
            children: [
              const Positioned(
                left: 23,
                top: 34,
                bottom: 34,
                child: ColoredBox(
                  color: Color(0xFFBCD2C1),
                  child: SizedBox(width: 2),
                ),
              ),
              Column(
                spacing: 10,
                children: [
                  for (final lesson in unit.lessons)
                    _LessonStep(
                      lesson: lesson,
                      status: statuses[lesson.id] ?? LessonStatus.locked,
                      onTap: () => onLessonSelected(lesson),
                    ),
                ],
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _LessonStep extends StatelessWidget {
  const _LessonStep({
    required this.lesson,
    required this.status,
    required this.onTap,
  });

  final LessonModel lesson;
  final LessonStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (label, icon, fill, iconColor) = switch (status) {
      LessonStatus.completed => (
        'Tamamlandı · ${lesson.minutes} dk',
        Icons.check_rounded,
        SozColors.mint,
        SozColors.muted,
      ),
      LessonStatus.available => (
        'Sıradaki · ${lesson.minutes} dk',
        lesson.exercises.firstOrNull?.type.icon ?? Icons.play_arrow_rounded,
        SozColors.green,
        Colors.white,
      ),
      LessonStatus.locked => (
        'Önceki dersi tamamla',
        Icons.lock_outline_rounded,
        const Color(0xFFE9EEE6),
        SozColors.muted,
      ),
    };
    final available = status == LessonStatus.available;
    return Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: fill,
          child: Icon(icon, size: 20, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Material(
            color: available ? SozColors.mint : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: BorderSide(
                color: available ? SozColors.mint : SozColors.line,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: status == LessonStatus.locked ? null : onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 68),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(13, 10, 12, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 3,
                          children: [
                            Text(
                              lesson.title,
                              style: const TextStyle(
                                color: SozColors.ink,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              label,
                              style: TextStyle(
                                color: available
                                    ? SozColors.green
                                    : SozColors.muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (available)
                        const Icon(
                          Icons.arrow_forward_rounded,
                          color: SozColors.green,
                          size: 18,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
