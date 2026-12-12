abstract interface class AuthRepository {
  /// Starts or resumes an anonymous session and returns its stable ID.
  Future<String> signInAnonymously();
}
