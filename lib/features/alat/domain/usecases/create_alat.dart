import 'package:peminjaman_alat_app/features/alat/domain/entities/alat.dart';
import '../repositories/alat_repository.dart';

class CreateAlat {
  final AlatRepository repository;

  CreateAlat(this.repository);

  Future<Alat> execute(Alat alat) {
    return repository.createAlat(alat);
  }
}
