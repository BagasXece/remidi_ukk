import '../entities/sub_kategori.dart';
import '../repositories/kategori_repository.dart';

class UpdateSubKategori {
  final KategoriRepository repository;

  UpdateSubKategori(this.repository);

  Future<SubKategori> execute(SubKategori subKategori) {
    return repository.updateSubKategori(subKategori);
  }
}
