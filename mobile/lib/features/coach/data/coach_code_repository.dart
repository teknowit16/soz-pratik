import 'package:soz_pratik/core/data/local_database.dart';

/// The practice code the learner typed. It stays on this device and is sent
/// only as a header to the coach routes. It is not the xAI key.
abstract interface class CoachCodeRepository {
  Future<String?> load();

  Future<void> save(String code);

  Future<void> clear();
}

class LocalCoachCodeRepository implements CoachCodeRepository {
  const LocalCoachCodeRepository(this.database);

  static const key = 'coach-access-code';
  static const minLength = 8;
  static const maxLength = 64;

  final LocalDatabase database;

  @override
  Future<String?> load() async {
    final stored = await database.read(key);
    if (stored == null) return null;
    final code = stored.trim();
    if (code.length < minLength || code.length > maxLength) return null;
    return code;
  }

  @override
  Future<void> save(String code) async {
    final trimmed = code.trim();
    if (trimmed.length < minLength || trimmed.length > maxLength) {
      throw const FormatException('practice code length');
    }
    await database.write(key, trimmed);
  }

  @override
  Future<void> clear() => database.delete(key);
}
