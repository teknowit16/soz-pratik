import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/curriculum/curriculum_catalog.dart';

extension ExerciseTypePresentation on ExerciseType {
  IconData get icon => switch (this) {
    ExerciseType.breathing => Icons.air_rounded,
    ExerciseType.reading => Icons.menu_book_outlined,
    ExerciseType.speech => Icons.graphic_eq_rounded,
  };

  String get label => switch (this) {
    ExerciseType.breathing => 'Nefes',
    ExerciseType.reading => 'Okuma',
    ExerciseType.speech => 'Konuşma',
  };
}

extension ExercisePresentation on ExerciseModel {
  String get detailLabel => switch (parameters) {
    BreathingParameters(:final rounds) => 'Rehberli · $rounds tur',
    ReadingParameters() => 'Sesli okuma',
    SpeechParameters() => 'Sesli konuşma',
  };
}

class ExerciseTile extends StatelessWidget {
  const ExerciseTile({
    super.key,
    required this.exercise,
    this.onTap,
    this.detail,
    this.completed = false,
  });

  final ExerciseModel exercise;
  final VoidCallback? onTap;
  final String? detail;
  final bool completed;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: SozColors.line),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: SozColors.mint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(exercise.type.icon, size: 20, color: SozColors.green),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.title,
                    style: const TextStyle(
                      color: SozColors.ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    detail ?? exercise.detailLabel,
                    style: const TextStyle(
                      color: SozColors.muted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            if (completed || onTap != null) ...[
              const SizedBox(width: 8),
              Icon(
                completed ? Icons.check_rounded : Icons.arrow_forward_rounded,
                color: SozColors.green,
                size: 19,
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class BreathPhaseChips extends StatelessWidget {
  const BreathPhaseChips({super.key, required this.parameters, this.active});

  final BreathingParameters parameters;
  final int? active;

  @override
  Widget build(BuildContext context) {
    final phases = [
      ('Nefes al', parameters.inhaleSeconds),
      ('Tut', parameters.holdSeconds),
      ('Nefes ver', parameters.exhaleSeconds),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        for (final (index, phase) in phases.indexed)
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 3),
              decoration: BoxDecoration(
                color: active == null || active == index
                    ? SozColors.mint
                    : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: active == null || active == index
                      ? SozColors.mint
                      : SozColors.line,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    phase.$1,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: SozColors.green,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${phase.$2} sn',
                    style: const TextStyle(
                      color: SozColors.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class ExerciseHeader extends StatelessWidget {
  const ExerciseHeader({
    super.key,
    required this.title,
    required this.onClose,
    this.badge,
    this.back = false,
  });

  final String title;
  final String? badge;
  final VoidCallback onClose;
  final bool back;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        tooltip: back ? 'Geri' : 'Kapat',
        onPressed: onClose,
        style: IconButton.styleFrom(
          fixedSize: const Size.square(48),
          backgroundColor: Colors.white,
          foregroundColor: SozColors.green,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        icon: Icon(
          back ? Icons.arrow_back_rounded : Icons.close_rounded,
          size: 20,
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          title,
          style: const TextStyle(
            color: SozColors.ink,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      if (badge case final label?)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
          decoration: BoxDecoration(
            color: SozColors.mint,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: SozColors.green,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
    ],
  );
}

class ExerciseKicker extends StatelessWidget {
  const ExerciseKicker(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: const TextStyle(
      color: SozColors.green,
      fontSize: 11,
      letterSpacing: 1.5,
      fontWeight: FontWeight.w800,
    ),
  );
}
