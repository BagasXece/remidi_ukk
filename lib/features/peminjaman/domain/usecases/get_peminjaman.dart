import '../entities/peminjaman.dart';
import '../repositories/peminjaman_repository.dart';

class GetPeminjaman {
  final PeminjamanRepository repository;

  GetPeminjaman(this.repository);

  Future<List<Peminjaman>> execute() async {
    return await repository.getAllPeminjaman();
  }
}
