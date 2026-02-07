import '../repositories/kategori_repository.dart';

class DeleteSubKategori {
  final KategoriRepository repository;

  DeleteSubKategori(this.repository);

  Future<void> execute(String id) {
    return repository.deleteSubKategori(id);
  }
}
