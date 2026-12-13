import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/features/progress/progress.dart';

import '../data/local_ladder_repository.dart';
import '../data/local_thought_record_repository.dart';
import '../domain/active_time.dart';
import '../domain/fear_ladder.dart';
import '../domain/thought_record.dart';

final ladderRepositoryProvider = Provider<LadderRepository>(
  (ref) => LocalLadderRepository(
    ref.watch(localDatabaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final thoughtRecordRepositoryProvider = Provider<ThoughtRecordRepository>(
  (ref) => LocalThoughtRecordRepository(ref.watch(localDatabaseProvider)),
);

/// Creates the monotonic clock behind active-time measurement; tests
/// override it to control elapsed time exactly.
final exerciseClockProvider = Provider<MonotonicClock>(
  (ref) => StopwatchClock(),
);

/// Generates ids for new journal entries; overridable for deterministic tests.
final practiceIdProvider = Provider<String Function()>((ref) {
  var counter = 0;
  return () =>
      '${ref.read(clockProvider)().microsecondsSinceEpoch}-${counter++}';
});
