import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'engagement_controller.dart';

/// Cancels scheduled practice reminders.
///
/// The engagement document lives in the shared document store and disappears
/// with its `clear()`. After that clear, invalidate [engagementControllerProvider]
/// so the reminder toggle and badges render the empty state.
final engagementDataEraserProvider = Provider<Future<void> Function()>((ref) {
  final scheduler = ref.watch(reminderSchedulerProvider);
  return scheduler.cancel;
});
