import 'package:soz_pratik/features/journey/journey.dart';

/// How far a level is once an exercise has been recorded, mirroring the
/// journey rules: each exercise counts once; the level earns 1–3 stars from
/// the number of full passes.
final class LevelPreview {
  const LevelPreview({
    required this.done,
    required this.total,
    required this.stars,
  });

  factory LevelPreview.of(
    JourneyLevel level,
    Map<String, int> exerciseCounts, {
    String? alsoCompleting,
  }) {
    final counts = [
      for (final exercise in level.exercises)
        (exerciseCounts[exercise.id] ?? 0) +
            (exercise.id == alsoCompleting ? 1 : 0),
    ];
    final done = counts.where((count) => count > 0).length;
    final passes = counts.isEmpty ? 0 : counts.reduce((a, b) => a < b ? a : b);
    final complete = counts.isNotEmpty && done == counts.length;
    return LevelPreview(
      done: done,
      total: counts.length,
      stars: complete ? passes.clamp(1, 3) : 0,
    );
  }

  final int done;
  final int total;
  final int stars;

  bool get isComplete => total > 0 && done == total;
  double get ratio => total == 0 ? 0 : done / total;
}
