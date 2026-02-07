import '../../../../models/user_model.dart';

abstract class UserRepository {
  Future<List<AppUser>> getUsers();
  Future<void> createUser(AppUser user, String password);
  Future<void> updateUser(AppUser user);
  Future<void> deleteUser(String id);
}
