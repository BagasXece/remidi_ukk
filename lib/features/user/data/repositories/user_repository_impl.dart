import '../../../../models/user_model.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/user_remote_data_source.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource remoteDataSource;

  UserRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<AppUser>> getUsers() async {
    return await remoteDataSource.getUsers();
  }

  @override
  Future<void> createUser(AppUser user, String password) async {
    return await remoteDataSource.createUser(user, password);
  }

  @override
  Future<void> updateUser(AppUser user) async {
    return await remoteDataSource.updateUser(user);
  }

  @override
  Future<void> deleteUser(String id) async {
    return await remoteDataSource.deleteUser(id);
  }
}
