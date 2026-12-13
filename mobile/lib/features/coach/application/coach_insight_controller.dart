import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/core/data/local_database.dart';

import '../data/coach_insight_repository.dart';
import '../domain/coach_insight.dart';
import '../domain/speaking_situation.dart';

final coachInsightRepositoryProvider = Provider<CoachInsightRepository>(
  (ref) => LocalCoachInsightRepository(ref.watch(localDatabaseProvider)),
);

/// Overridable clock so tests can pin a note's time.
final coachInsightClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

final coachInsightsProvider =
    AsyncNotifierProvider<CoachInsightController, List<CoachInsight>>(
      CoachInsightController.new,
    );

class CoachInsightController extends AsyncNotifier<List<CoachInsight>> {
  @override
  Future<List<CoachInsight>> build() =>
      ref.watch(coachInsightRepositoryProvider).load();

  /// Keeps the newest note for a situation. Repeating the same situation in
  /// the same place updates that note instead of stacking copies.
  Future<void> record({
    required SpeakingSituation situation,
    required String place,
    String? focus,
  }) async {
    final current = state.value ?? await future;
    final at = ref.read(coachInsightClockProvider)();
    final trimmedFocus = _focus(focus);
    final next = [...current];
    if (next.isNotEmpty &&
        next.first.situation == situation &&
        next.first.place == place) {
      next[0] = next.first.copyWith(at: at, focus: () => trimmedFocus);
    } else {
      next.insert(
        0,
        CoachInsight(
          situation: situation,
          place: place,
          focus: trimmedFocus,
          at: at,
        ),
      );
    }
    final saved = await ref
        .read(coachInsightRepositoryProvider)
        .save(next);
    if (ref.mounted) state = AsyncData(saved);
  }

  static String? _focus(String? focus) {
    final value = focus?.trim();
    if (value == null || value.isEmpty) return null;
    final runes = value.runes.toList();
    return runes.length <= 80
        ? value
        : String.fromCharCodes(runes.take(80));
  }
}
