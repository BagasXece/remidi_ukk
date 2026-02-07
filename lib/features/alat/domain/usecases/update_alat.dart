import '../entities/alat.dart';
import '../repositories/alat_repository.dart';

class UpdateAlat {
  final AlatRepository repository;

  UpdateAlat(this.repository);

  Future<Alat> execute(Alat alat) {
    return repository.updateAlat(alat);
  }
}
