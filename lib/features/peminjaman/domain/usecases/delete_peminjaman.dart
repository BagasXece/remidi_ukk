import '../repositories/peminjaman_repository.dart';

class DeletePeminjaman {
  final PeminjamanRepository repository;

  DeletePeminjaman(this.repository);

  Future<void> execute(String id) async {
    return await repository.deletePeminjaman(id);
  }
}
