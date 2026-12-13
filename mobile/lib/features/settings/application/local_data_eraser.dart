import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/features/assessment/assessment.dart';
import 'package:soz_pratik/features/coach/application/coach_data_eraser.dart';
import 'package:soz_pratik/features/coach/application/coach_providers.dart';
import 'package:soz_pratik/features/profile/profile.dart';
import 'package:soz_pratik/features/progress/progress.dart';

/// Removes data a feature keeps outside the shared document store, such as
/// audio files. Must be safe to run again after a failure.
typedef DataEraser = Future<void> Function();

/// Registration point for features with data outside the document store.
/// Override it (or add to the list) where the app is composed, for example to
/// delete voice takes.
final extraDataErasersProvider = Provider<List<DataEraser>>((ref) => const []);

final localDataEraserProvider = Provider<LocalDataEraser>((ref) {
  final database = ref.watch(localDatabaseProvider);
  final sessions = ref.watch(sessionRepositoryProvider);
  return LocalDataEraser(
    erasers: [
      () async {
        for (final record in await sessions.list()) {
          await sessions.delete(record.id);
        }
      },
      ref.watch(coachDataEraserProvider),
      ...ref.watch(extraDataErasersProvider),
    ],
    clearDocuments: database.clear,
    onErased: () {
      ref
        ..invalidate(profileStateProvider)
        ..invalidate(progressProvider)
        ..invalidate(appLanguageProvider)
        ..invalidate(coachConsentProvider);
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
