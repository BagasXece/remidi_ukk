import '../repositories/user_repository.dart';

class DeleteUser {
  final UserRepository repository;

  DeleteUser(this.repository);

  Future<void> execute(String id) {
    return repository.deleteUser(id);
  }
}
