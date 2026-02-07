import '../../../../models/user_model.dart';
import '../repositories/user_repository.dart';

class GetUsers {
  final UserRepository repository;

  GetUsers(this.repository);

  Future<List<AppUser>> execute() {
    return repository.getUsers();
  }
}
