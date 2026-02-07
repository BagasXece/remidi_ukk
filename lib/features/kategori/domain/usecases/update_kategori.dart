import '../entities/kategori.dart';
import '../repositories/kategori_repository.dart';

class UpdateKategori {
  final KategoriRepository repository;

  UpdateKategori(this.repository);

  Future<Kategori> execute(Kategori kategori) {
    return repository.updateKategori(kategori);
  }
}
