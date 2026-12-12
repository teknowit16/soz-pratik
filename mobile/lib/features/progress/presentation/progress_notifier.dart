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

class ProgressNotifier extends AsyncNotifier<PracticeProgress> {
  @override
  Future<PracticeProgress> build() =>
      ref.watch(progressRepositoryProvider).load();

  Future<void> completeLesson(
    String lessonId, {
    required String title,
    required int minutes,
  }) => addPractice(title: title, minutes: minutes, lessonId: lessonId);

  Future<void> addPractice({
    required String title,
    required int minutes,
    String? lessonId,
  }) async {
    final progress = await ref
        .read(progressRepositoryProvider)
        .add(
          PracticeEntry(
            title: title,
            minutes: minutes,
            lessonId: lessonId,
            completedAt: DateTime.now(),
          ),
        );
    if (ref.mounted) state = AsyncData(progress);
  }

  Future<void> setWeeklyTarget(int minutes) async {
    final progress = await ref
        .read(progressRepositoryProvider)
        .setWeeklyTarget(minutes);
    if (ref.mounted) state = AsyncData(progress);
  }
}
