import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/core/data/local_database.dart';

import '../data/session_review_repository.dart';
import '../domain/session_review.dart';

final sessionReviewRepositoryProvider = Provider<SessionReviewRepository>(
  (ref) => LocalSessionReviewRepository(ref.watch(localDatabaseProvider)),
);

final sessionReviewsProvider =
    AsyncNotifierProvider<SessionReviewController, List<SessionReview>>(
      SessionReviewController.new,
    );

class SessionReviewController extends AsyncNotifier<List<SessionReview>> {
  @override
  Future<List<SessionReview>> build() =>
      ref.watch(sessionReviewRepositoryProvider).load();

  /// Inserts [review] at the front and keeps the newest 50.
  Future<void> add(SessionReview review) async {
    final current = state.value ?? await future;
    final next = [
      review,
      ...current,
    ].take(LocalSessionReviewRepository.maxReviews).toList();
    final saved = await ref.read(sessionReviewRepositoryProvider).save(next);
    if (ref.mounted) state = AsyncData(saved);
  }
}
