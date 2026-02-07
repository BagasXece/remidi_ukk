import 'dart:typed_data';
import '../../domain/entities/alat.dart';
import '../../domain/repositories/alat_repository.dart';
import '../datasources/alat_remote_data_source.dart';

class AlatRepositoryImpl implements AlatRepository {
  final AlatRemoteDataSource remoteDataSource;

  AlatRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Alat>> getAllAlat() async {
    try {
      return await remoteDataSource.getAllAlat();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Alat> getAlatById(String id) async {
    try {
      return await remoteDataSource.getAlatById(id);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Alat> createAlat(Alat alat) async {
    try {
      // Validasi data sebelum create
      _validateAlatData(alat);

      return await remoteDataSource.createAlat(alat);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<Alat>> createBulkAlat(List<Alat> alats) async {
    try {
      for (final alat in alats) {
        _validateAlatData(alat);
      }
      return await remoteDataSource.createBulkAlat(alats);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Alat> updateAlat(Alat alat) async {
    try {
      // Validasi data sebelum update
      _validateAlatData(alat);

      return await remoteDataSource.updateAlat(alat);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> deleteAlat(String id) async {
    try {
      await remoteDataSource.deleteAlat(id);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<String> uploadFoto(
    Uint8List imageBytes,
    String fileName,
    String alatId,
  ) async {
    try {
      // Validasi file (5MB)
      if (imageBytes.length > 5 * 1024 * 1024) {
        throw Exception('File terlalu besar. Maksimal 5MB');
      }

      final allowedExtensions = ['jpg', 'jpeg', 'png', 'gif'];
      final extension = fileName.split('.').last.toLowerCase();
      if (!allowedExtensions.contains(extension)) {
        throw Exception(
          'Format file tidak didukung. Gunakan JPG, PNG, atau GIF',
        );
      }

      return await remoteDataSource.uploadFoto(imageBytes, fileName, alatId);
    } catch (e) {
      rethrow;
    }
  }

  void _validateAlatData(Alat alat) {
    if (alat.nama.isEmpty) {
      throw Exception('Nama alat wajib diisi');
    }

    if (alat.subKategoriId.isEmpty) {
      throw Exception('Sub kategori wajib dipilih');
    }

    if (alat.hargaPerkiraan <= 0) {
      throw Exception('Harga perkiraan harus lebih dari 0');
    }

    // Validasi kondisi dan status konsisten
    if (alat.kondisi == KondisiAlat.baik) {
      if (![
        StatusAlat.tersedia,
        StatusAlat.dipesan,
        StatusAlat.dipinjam,
      ].contains(alat.status)) {
        throw Exception(
          'Alat dengan kondisi baik harus berstatus tersedia, dipesan, atau dipinjam',
        );
      }
    } else if (alat.kondisi == KondisiAlat.rusak) {
      if (![
        StatusAlat.perbaikan,
        StatusAlat.tidak_tersedia,
      ].contains(alat.status)) {
        throw Exception(
          'Alat dengan kondisi rusak harus berstatus perbaikan atau tidak tersedia',
        );
      }
    } else if (alat.kondisi == KondisiAlat.hilang) {
      if (alat.status != StatusAlat.tidak_tersedia) {
        throw Exception(
          'Alat dengan kondisi hilang harus berstatus tidak tersedia',
        );
      }
    }
  }
}
