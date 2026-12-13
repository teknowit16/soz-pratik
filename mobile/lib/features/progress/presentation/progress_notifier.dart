import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/core/data/local_database.dart';

import '../data/local_progress_repository.dart';
import '../domain/practice_progress.dart';

final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => LocalProgressRepository(ref.watch(localDatabaseProvider)),
);

final progressProvider =
    AsyncNotifierProvider<ProgressNotifier, PracticeProgress>(
      ProgressNotifier.new,
    );

final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

class ProgressNotifier extends AsyncNotifier<PracticeProgress> {
  @override
  Future<PracticeProgress> build() =>
      ref.watch(progressRepositoryProvider).load();

  /// Records one completed journey exercise. [activeTime] is rounded up to
  /// whole minutes (at least one).
  Future<void> recordExercise({
    required String exerciseId,
    required String levelId,
    required int xp,
    required Duration activeTime,
    int? selfRating,
  }) => _add(
    PracticeEntry(
      kind: PracticeKind.exercise,
      activityId: exerciseId,
      levelId: levelId,
      minutes: _minutes(activeTime),
      xp: xp,
      selfRating: selfRating,
      completedAt: ref.read(clockProvider)(),
    ),
  );

  Future<void> recordCoachSession({
    required String scenario,
    required Duration activeTime,
    int xp = 10,
  }) => _add(
    PracticeEntry(
      kind: PracticeKind.coach,
      activityId: scenario,
      minutes: _minutes(activeTime),
      xp: xp,
      completedAt: ref.read(clockProvider)(),
    ),
  );

  Future<void> recordRecording({required Duration length}) => _add(
    PracticeEntry(
      kind: PracticeKind.recording,
      activityId: 'recording',
      minutes: _minutes(length),
      completedAt: ref.read(clockProvider)(),
    ),
  );

  Future<void> setWeeklyTarget(int minutes) async {
    final progress = await ref
        .read(progressRepositoryProvider)
        .setWeeklyTarget(minutes);
    if (ref.mounted) state = AsyncData(progress);
  }

  Future<void> _add(PracticeEntry entry) async {
    final progress = await ref.read(progressRepositoryProvider).add(entry);
    if (ref.mounted) state = AsyncData(progress);
  }

  static int _minutes(Duration time) =>
      time <= Duration.zero ? 1 : ((time.inSeconds + 59) ~/ 60).clamp(1, 120);
}
