import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/features/audio/audio.dart';

import 'session_repository.dart';

/// Erases everything the voice, assessment and recordings features keep:
/// assessment results, practice takes, unsaved previews and, on web, the
/// in-memory blobs behind them. It has the shape of the settings feature's
/// `DataEraser` (`Future<void> Function()`) and may be run again after a
/// failure.
///
/// Results go first, then every take and draft, so a failed run leaves the
/// references needed to retry. Afterwards [sessionListProvider] and
/// [takeListProvider] are invalidated so open screens re-read; the stores
/// also announce the change to widgets that hold a take.
final voiceDataEraserProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    await ref.read(sessionRepositoryProvider).deleteAll();
    await ref.read(deleteAllTakesProvider)();
    if (ref.mounted) {
      ref
        ..invalidate(sessionListProvider)
        ..invalidate(takeListProvider);
    }
  };
});
