import '../domain/auth_repository.dart';

/// Reuses the existing guest profile ID instead of storing a second identity.
final class LocalAuthRepository implements AuthRepository {
  const LocalAuthRepository(this._readGuestId);

  final Future<String> Function() _readGuestId;

  @override
  Future<String> signInAnonymously() => _readGuestId();
}
