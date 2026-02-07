import '../../domain/entities/peminjaman.dart';

abstract class PeminjamanLocalDataSource {
  Future<List<Peminjaman>> getCachedPeminjaman();
  Future<void> cachePeminjaman(List<Peminjaman> peminjamanList);
}

class PeminjamanLocalDataSourceImpl implements PeminjamanLocalDataSource {
  @override
  Future<List<Peminjaman>> getCachedPeminjaman() async {
    // Implementation for local caching (e.g., using Shared Preferences or Hive)
    return [];
  }

  @override
  Future<void> cachePeminjaman(List<Peminjaman> peminjamanList) async {
    // Implementation for local caching
  }
}
