import 'dart:convert';
import 'dart:math';

import 'package:soz_pratik/core/data/local_database.dart';

import '../domain/profile_repository.dart';
import '../domain/user_model.dart';

final class LocalProfileRepository implements ProfileRepository {
  LocalProfileRepository(this._database);

  static const _documentKey = 'profile';
  final LocalDatabase _database;

  @override
  Future<UserModel> loadOrCreateGuest() async {
    final existing = await _database.read(_documentKey);
    if (existing != null) {
      return UserModel.fromJson(jsonDecode(existing) as Map<String, Object?>);
    }

    final random = Random.secure();
    final token = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final guest = UserModel(id: 'guest-$token');
    await save(guest);
    return guest;
  }

  @override
  Future<void> save(UserModel user) =>
      _database.write(_documentKey, jsonEncode(user.toJson()));
}
