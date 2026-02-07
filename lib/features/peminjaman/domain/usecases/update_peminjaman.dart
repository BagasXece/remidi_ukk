import '../entities/peminjaman.dart';
import '../repositories/peminjaman_repository.dart';

class UpdatePeminjaman {
  final PeminjamanRepository repository;

  UpdatePeminjaman(this.repository);

  Future<Peminjaman> execute(Peminjaman peminjaman) async {
    return await repository.updatePeminjaman(peminjaman);
  }
}
