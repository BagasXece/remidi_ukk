import '../entities/alat.dart';
import '../repositories/alat_repository.dart';

class GetAlatById {
  final AlatRepository repository;

  GetAlatById(this.repository);

  Future<Alat> execute(String id) {
    return repository.getAlatById(id);
  }
}
