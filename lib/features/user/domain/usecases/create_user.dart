import '../../../../models/user_model.dart';
import '../repositories/user_repository.dart';

class CreateUser {
  final UserRepository repository;

  CreateUser(this.repository);

  Future<void> execute(AppUser user, String password) {
    return repository.createUser(user, password);
  }
}
