import '../../../../models/user_model.dart';
import '../repositories/user_repository.dart';

class UpdateUser {
  final UserRepository repository;

  UpdateUser(this.repository);

  Future<void> execute(AppUser user) {
    return repository.updateUser(user);
  }
}
