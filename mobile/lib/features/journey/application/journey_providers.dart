import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/features/progress/progress.dart';

import '../data/journey_repository.dart';
import '../domain/journey_models.dart';
import '../domain/journey_progress.dart';

final journeyRepositoryProvider = Provider<JourneyRepository>(
  (ref) => JourneyRepository(rootBundle),
);

final journeyCatalogProvider = FutureProvider<JourneyCatalog>(
  (ref) => ref.watch(journeyRepositoryProvider).load(),
);

/// Combines the catalog with recorded practice. Loading or error states of
/// either input propagate.
final journeyProgressProvider = Provider<AsyncValue<JourneyProgress>>((ref) {
  final catalog = ref.watch(journeyCatalogProvider);
  final progress = ref.watch(progressProvider);
  return switch ((catalog, progress)) {
    (AsyncData(value: final c), AsyncData(value: final p)) => AsyncData(
      JourneyProgress.compute(c, p.exerciseCounts),
    ),
    (AsyncError(:final error, :final stackTrace), _) ||
    (
      _,
      AsyncError(:final error, :final stackTrace),
    ) => AsyncError(error, stackTrace),
    _ => const AsyncLoading(),
  };
});
