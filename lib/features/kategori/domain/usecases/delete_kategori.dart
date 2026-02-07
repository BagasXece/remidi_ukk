import '../repositories/kategori_repository.dart';

class DeleteKategori {
  final KategoriRepository repository;

  DeleteKategori(this.repository);

  Future<void> execute(String id) {
    return repository.deleteKategori(id);
  }
}
