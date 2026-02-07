import 'package:peminjaman_alat_app/features/denda_tarif/data/datasources/denda_tarif_remote_data_source.dart';
import 'package:peminjaman_alat_app/features/denda_tarif/data/models/denda_tarif_model.dart';
import 'package:peminjaman_alat_app/features/denda_tarif/domain/entities/denda_tarif.dart';
import 'package:peminjaman_alat_app/features/denda_tarif/domain/repositories/denda_tarif_repository.dart';

class DendaTarifRepositoryImpl implements DendaTarifRepository {
  final DendaTarifRemoteDataSource remoteDataSource;

  DendaTarifRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<DendaTarif>> getDendaTarif() async {
    try {
      return await remoteDataSource.getDendaTarif();
    } catch (e) {
      throw Exception('Gagal mengambil data denda tarif: $e');
    }
  }

  @override
  Future<DendaTarif> getDendaTarifById(String id) async {
    // This is optional if needed, usually we fetch all and find in list or fetch by ID
    // For now, simplify and fetch all then filter if repo interface requires it
    final list = await remoteDataSource.getDendaTarif();
    return list.firstWhere((element) => element.id == id);
  }

  @override
  Future<List<DendaTarif>> getDendaTarifBySubKategori(
    String subKategoriId,
  ) async {
    final list = await remoteDataSource.getDendaTarif();
    return list
        .where((element) => element.subKategoriId == subKategoriId)
        .toList();
  }

  @override
  Future<DendaTarif> createDendaTarif(DendaTarif dendaTarif) async {
    try {
      final model = DendaTarifModel(
        id: dendaTarif.id,
        subKategoriId: dendaTarif.subKategoriId,
        jenisDenda: dendaTarif.jenisDenda,
        tarif: dendaTarif.tarif,
        keterangan: dendaTarif.keterangan,
        createdAt: dendaTarif.createdAt,
      );
      return await remoteDataSource.createDendaTarif(model);
    } catch (e) {
      throw Exception('Gagal membuat denda tarif: $e');
    }
  }

  @override
  Future<DendaTarif> updateDendaTarif(DendaTarif dendaTarif) async {
    try {
      final model = DendaTarifModel(
        id: dendaTarif.id,
        subKategoriId: dendaTarif.subKategoriId,
        jenisDenda: dendaTarif.jenisDenda,
        tarif: dendaTarif.tarif,
        keterangan: dendaTarif.keterangan,
        createdAt: dendaTarif.createdAt,
      );
      return await remoteDataSource.updateDendaTarif(model);
    } catch (e) {
      throw Exception('Gagal memperbarui denda tarif: $e');
    }
  }

  @override
  Future<void> deleteDendaTarif(String id) async {
    try {
      await remoteDataSource.deleteDendaTarif(id);
    } catch (e) {
      throw Exception('Gagal menghapus denda tarif: $e');
    }
  }
}
