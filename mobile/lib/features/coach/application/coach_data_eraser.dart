import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/features/settings/application/local_data_eraser.dart';

import 'chat_controller.dart';

/// Drops what the coach holds in memory: every open conversation. Nothing else
/// lives outside the document store (the AI decision is kept there and goes
/// with `LocalDatabase.clear()`), so this eraser has no files to delete.
///
/// The eraser runs before the document store is cleared. After the whole erase
/// the app must also `ref.invalidate(coachConsentProvider)` so the Coach tab
/// re-reads the stored decision and shows "undecided" again.
final coachDataEraserProvider = Provider<DataEraser>(
  (ref) =>
      () async => ref.invalidate(chatControllerProvider),
);
