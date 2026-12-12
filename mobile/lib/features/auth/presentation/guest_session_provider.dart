import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/features/profile/profile.dart';

/// Starts the local guest session without requiring sign-in or onboarding.
final guestSessionProvider = Provider<AsyncValue<String>>(
  (ref) => ref.watch(profileStateProvider).whenData((profile) => profile.id),
);
