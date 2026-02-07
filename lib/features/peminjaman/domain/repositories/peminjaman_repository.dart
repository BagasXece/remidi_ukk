import 'package:peminjaman_alat_app/features/peminjaman/domain/entities/peminjaman.dart';
import 'package:peminjaman_alat_app/features/peminjaman/domain/entities/peminjaman_item.dart';
import 'package:peminjaman_alat_app/features/peminjaman/domain/entities/peminjaman_status.dart';
import 'package:peminjaman_alat_app/models/user_model.dart';

abstract class PeminjamanRepository {
  Future<List<Peminjaman>> getAllPeminjaman();
  Future<Peminjaman> getPeminjamanById(String id);
  Future<Peminjaman> createPeminjaman(Peminjaman peminjaman);
  Future<Peminjaman> updatePeminjaman(Peminjaman peminjaman);
  Future<void> deletePeminjaman(String id);

  // Item operations
  Future<PeminjamanItem> addPeminjamanItem({
    required String peminjamanId,
    required String alatId,
    required DateTime jatuhTempo,
  });
  Future<void> removePeminjamanItem(String itemId);

  // Status operations
  Future<Peminjaman> updatePeminjamanStatus(
    String peminjamanId,
    PeminjamanStatus status,
    String userId,
  );
  Future<PeminjamanItem> updateItemStatus(
    String itemId,
    PeminjamanItemStatus status,
  );

  // Lookups
  Future<List<AppUser>> searchUsers(String query);
  Future<List<dynamic>> searchAvailableAlat(String query);
  Future<bool> checkAlatAvailability(String alatId);

  // Stats
  Future<Map<String, dynamic>> getPeminjamanStats();
}
