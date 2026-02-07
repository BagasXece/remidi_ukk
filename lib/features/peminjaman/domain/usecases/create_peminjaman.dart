import '../entities/peminjaman.dart';
import '../repositories/peminjaman_repository.dart';

class CreatePeminjaman {
  final PeminjamanRepository repository;

  CreatePeminjaman(this.repository);

  Future<Peminjaman> execute(Peminjaman peminjaman) async {
    return await repository.createPeminjaman(peminjaman);
  }
}
