import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/core/data/local_database.dart';

import '../data/coach_code_repository.dart';

final coachCodeRepositoryProvider = Provider<CoachCodeRepository>(
  (ref) => LocalCoachCodeRepository(ref.watch(localDatabaseProvider)),
);

final coachCodeProvider = AsyncNotifierProvider<CoachCodeNotifier, String?>(
  CoachCodeNotifier.new,
);

class CoachCodeNotifier extends AsyncNotifier<String?> {
  @override
  Future<String?> build() => ref.watch(coachCodeRepositoryProvider).load();

  /// The code to send now, re-read so a change in Settings applies at once.
  Future<String?> current() async {
    try {
      return await ref.read(coachCodeRepositoryProvider).load();
    } on Exception {
      return null;
    }
  }

  Future<void> save(String code) async {
    await ref.read(coachCodeRepositoryProvider).save(code);
    if (ref.mounted) state = AsyncData(code.trim());
  }
}
