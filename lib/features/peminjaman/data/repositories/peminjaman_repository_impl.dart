import '../../domain/entities/peminjaman.dart';
import '../../domain/entities/peminjaman_item.dart';
import '../../domain/entities/peminjaman_status.dart';
import '../../domain/repositories/peminjaman_repository.dart';
import '../datasources/peminjaman_remote_data_source.dart';
import 'package:peminjaman_alat_app/models/user_model.dart';

class PeminjamanRepositoryImpl implements PeminjamanRepository {
  final PeminjamanRemoteDataSource remoteDataSource;

  PeminjamanRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Peminjaman>> getAllPeminjaman() async {
    try {
      return await remoteDataSource.getAllPeminjaman();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Peminjaman> getPeminjamanById(String id) async {
    try {
      return await remoteDataSource.getPeminjamanById(id);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Peminjaman> createPeminjaman(Peminjaman peminjaman) async {
    try {
      _validatePeminjamanData(peminjaman);
      return await remoteDataSource.createPeminjaman(peminjaman);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Peminjaman> updatePeminjaman(Peminjaman peminjaman) async {
    try {
      _validatePeminjamanData(peminjaman);
      return await remoteDataSource.updatePeminjaman(peminjaman);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> deletePeminjaman(String id) async {
    try {
      await remoteDataSource.deletePeminjaman(id);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<PeminjamanItem> addPeminjamanItem({
    required String peminjamanId,
    required String alatId,
    required DateTime jatuhTempo,
  }) async {
    try {
      _validateItemData(peminjamanId, alatId, jatuhTempo);
      final item = PeminjamanItem.create(
        peminjamanId: peminjamanId,
        alatId: alatId,
        jatuhTempo: jatuhTempo,
      );
      return await remoteDataSource.addPeminjamanItem(item);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> removePeminjamanItem(String itemId) async {
    try {
      await remoteDataSource.removePeminjamanItem(itemId);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Peminjaman> updatePeminjamanStatus(
    String peminjamanId,
    PeminjamanStatus status,
    String userId,
  ) async {
    try {
      return await remoteDataSource.updatePeminjamanStatus(
        peminjamanId,
        status,
        userId,
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<PeminjamanItem> updateItemStatus(
    String itemId,
    PeminjamanItemStatus status,
  ) async {
    try {
      return await remoteDataSource.updateItemStatus(itemId, status);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<AppUser>> searchUsers(String query) async {
    try {
      return await remoteDataSource.searchUsers(query);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<dynamic>> searchAvailableAlat(String query) async {
    try {
      return await remoteDataSource.searchAvailableAlat(query);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<bool> checkAlatAvailability(String alatId) async {
    try {
      return await remoteDataSource.checkAlatAvailability(alatId);
    } catch (e) {
      return false;
    }
  }

  @override
  Future<Map<String, dynamic>> getPeminjamanStats() async {
    try {
      return await remoteDataSource.getPeminjamanStats();
    } catch (e) {
      rethrow;
    }
  }

  // Validation methods
  void _validatePeminjamanData(Peminjaman peminjaman) {
    if (peminjaman.peminjamId.isEmpty) {
      throw Exception('Peminjam wajib dipilih');
    }
  }

  void _validateItemData(
    String peminjamanId,
    String alatId,
    DateTime jatuhTempo,
  ) {
    if (peminjamanId.isEmpty) {
      throw Exception('Peminjaman ID tidak valid');
    }
    if (alatId.isEmpty) {
      throw Exception('Alat wajib dipilih');
    }

    // Bandingkan hanya tanggal saja (tanpa waktu)
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDate = DateTime(
      jatuhTempo.year,
      jatuhTempo.month,
      jatuhTempo.day,
    );

    if (targetDate.isBefore(today)) {
      throw Exception('Jatuh tempo tidak boleh di masa lalu');
    }
    if (targetDate.isAfter(today.add(const Duration(days: 365)))) {
      throw Exception('Jatuh tempo maksimal 1 tahun');
    }
  }
}
