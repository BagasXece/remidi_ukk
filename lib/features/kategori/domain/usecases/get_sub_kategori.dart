import '../entities/sub_kategori.dart';
import '../repositories/kategori_repository.dart';

class GetSubKategori {
  final KategoriRepository repository;

  GetSubKategori(this.repository);

  Future<List<SubKategori>> execute() {
    return repository.getAllSubKategori();
  }
}
