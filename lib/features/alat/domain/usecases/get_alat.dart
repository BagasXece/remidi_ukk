import '../entities/alat.dart';
import '../repositories/alat_repository.dart';

class GetAlat {
  final AlatRepository repository;

  GetAlat(this.repository);

  Future<List<Alat>> execute() {
    return repository.getAllAlat();
  }
}
