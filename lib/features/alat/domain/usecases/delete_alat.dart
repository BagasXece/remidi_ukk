import '../repositories/alat_repository.dart';

class DeleteAlat {
  final AlatRepository repository;

  DeleteAlat(this.repository);

  Future<void> execute(String id) {
    return repository.deleteAlat(id);
  }
}
