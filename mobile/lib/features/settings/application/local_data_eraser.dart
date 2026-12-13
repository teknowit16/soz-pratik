import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/features/assessment/assessment.dart';
import 'package:soz_pratik/features/coach/application/coach_data_eraser.dart';
import 'package:soz_pratik/features/coach/application/coach_insight_controller.dart';
import 'package:soz_pratik/features/coach/application/coach_providers.dart';
import 'package:soz_pratik/features/coach/application/session_review_controller.dart';
import 'package:soz_pratik/features/engagement/engagement.dart';
import 'package:soz_pratik/features/intake/application/intake_controller.dart';
import 'package:soz_pratik/features/profile/profile.dart';
import 'package:soz_pratik/features/progress/progress.dart';

/// Removes data a feature keeps outside the shared document store, such as
/// audio files. Must be safe to run again after a failure.
typedef DataEraser = Future<void> Function();

/// Registration point for features with data outside the document store.
/// Override it (or add to the list) where the app is composed.
final extraDataErasersProvider = Provider<List<DataEraser>>((ref) => const []);

final localDataEraserProvider = Provider<LocalDataEraser>((ref) {
  final database = ref.watch(localDatabaseProvider);
  return LocalDataEraser(
    erasers: [
      ref.watch(voiceDataEraserProvider),
      ref.watch(coachDataEraserProvider),
      ref.watch(engagementDataEraserProvider),
      ...ref.watch(extraDataErasersProvider),
    ],
    clearDocuments: database.clear,
    onErased: () {
      ref
        ..invalidate(profileStateProvider)
        ..invalidate(progressProvider)
        ..invalidate(appLanguageProvider)
        ..invalidate(coachConsentProvider)
        ..invalidate(coachInsightsProvider)
        ..invalidate(sessionReviewsProvider)
        ..invalidate(intakeSnapshotProvider)
        ..invalidate(engagementControllerProvider);
    },
  );
});

/// Deletes everything söz. stores on the device.
///
/// File-backed data goes first and the document store is cleared last, so a
/// failed run leaves the references needed to retry; nothing is lost silently.
final class LocalDataEraser {
  LocalDataEraser({
    required this.erasers,
    required this.clearDocuments,
    required this.onErased,
  });

  final List<DataEraser> erasers;
  final Future<void> Function() clearDocuments;
  final void Function() onErased;

  Future<void> eraseAll() async {
    for (final eraser in erasers) {
      await eraser();
    }
    await clearDocuments();
    onErased();
  }
}
