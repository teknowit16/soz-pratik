import 'user_model.dart';

abstract interface class ProfileRepository {
  Future<UserModel> loadOrCreateGuest();
  Future<void> save(UserModel user);
}
