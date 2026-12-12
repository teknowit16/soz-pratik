import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/features/profile/profile.dart';

import '../data/local_auth_repository.dart';
import '../domain/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => LocalAuthRepository(
    () async => (await ref.read(profileStateProvider.future)).id,
  ),
);

final _guestSignInProvider = FutureProvider<String>(
  (ref) => ref.watch(authRepositoryProvider).signInAnonymously(),
);

/// Starts the local guest session without requiring sign-in or onboarding.
final guestSessionProvider = Provider<AsyncValue<String>>(
  (ref) => ref.watch(_guestSignInProvider),
);
