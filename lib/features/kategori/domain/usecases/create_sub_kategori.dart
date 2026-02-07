import '../entities/sub_kategori.dart';
import '../repositories/kategori_repository.dart';

class CreateSubKategori {
  final KategoriRepository repository;

  CreateSubKategori(this.repository);

  Future<SubKategori> execute(SubKategori subKategori) {
    return repository.createSubKategori(subKategori);
  }
}
