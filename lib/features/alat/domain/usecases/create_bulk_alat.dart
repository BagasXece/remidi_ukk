import 'package:peminjaman_alat_app/features/alat/domain/entities/alat.dart';
import '../repositories/alat_repository.dart';

class CreateBulkAlat {
  final AlatRepository repository;

  CreateBulkAlat(this.repository);

  Future<List<Alat>> execute(List<Alat> alats) {
    return repository.createBulkAlat(alats);
  }
}
