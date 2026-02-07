import '../entities/kategori.dart';
import '../repositories/kategori_repository.dart';

class GetKategori {
  final KategoriRepository repository;

  GetKategori(this.repository);

  Future<List<Kategori>> execute() {
    return repository.getAllKategori();
  }
}
