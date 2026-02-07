import '../../domain/entities/kategori.dart';
import '../../domain/entities/sub_kategori.dart';
import '../../domain/repositories/kategori_repository.dart';
import '../datasources/kategori_remote_data_source.dart';

class KategoriRepositoryImpl implements KategoriRepository {
  final KategoriRemoteDataSource remoteDataSource;

  KategoriRepositoryImpl({required this.remoteDataSource});

  // Kategori methods
  @override
  Future<List<Kategori>> getAllKategori() async {
    try {
      return await remoteDataSource.getAllKategori();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Kategori> getKategoriById(String id) async {
    try {
      return await remoteDataSource.getKategoriById(id);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Kategori> createKategori(Kategori kategori) async {
    try {
      _validateKategoriData(kategori);
      return await remoteDataSource.createKategori(kategori);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Kategori> updateKategori(Kategori kategori) async {
    try {
      _validateKategoriData(kategori);
      return await remoteDataSource.updateKategori(kategori);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> deleteKategori(String id) async {
    try {
      await remoteDataSource.deleteKategori(id);
    } catch (e) {
      rethrow;
    }
  }

  // SubKategori methods
  @override
  Future<List<SubKategori>> getAllSubKategori() async {
    try {
      return await remoteDataSource.getAllSubKategori();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<SubKategori>> getSubKategoriByKategoriId(String kategoriId) async {
    try {
      return await remoteDataSource.getSubKategoriByKategoriId(kategoriId);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<SubKategori> getSubKategoriById(String id) async {
    try {
      return await remoteDataSource.getSubKategoriById(id);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<SubKategori> createSubKategori(SubKategori subKategori) async {
    try {
      _validateSubKategoriData(subKategori);
      return await remoteDataSource.createSubKategori(subKategori);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<SubKategori> updateSubKategori(SubKategori subKategori) async {
    try {
      _validateSubKategoriData(subKategori);
      return await remoteDataSource.updateSubKategori(subKategori);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> deleteSubKategori(String id) async {
    try {
      await remoteDataSource.deleteSubKategori(id);
    } catch (e) {
      rethrow;
    }
  }

  // Combined methods
  @override
  Future<Map<String, dynamic>> getKategoriWithSubKategori() async {
    try {
      return await remoteDataSource.getKategoriWithSubKategori();
    } catch (e) {
      rethrow;
    }
  }

  // Validation methods
  void _validateKategoriData(Kategori kategori) {
    if (kategori.kode.isEmpty) {
      throw Exception('Kode kategori wajib diisi');
    }
    if (kategori.nama.isEmpty) {
      throw Exception('Nama kategori wajib diisi');
    }
    if (kategori.kode.length < 2) {
      throw Exception('Kode kategori minimal 2 karakter');
    }
    if (kategori.nama.length < 3) {
      throw Exception('Nama kategori minimal 3 karakter');
    }
  }

  void _validateSubKategoriData(SubKategori subKategori) {
    if (subKategori.kategoriId.isEmpty) {
      throw Exception('Kategori induk wajib dipilih');
    }
    if (subKategori.kode.isEmpty) {
      throw Exception('Kode sub kategori wajib diisi');
    }
    if (subKategori.nama.isEmpty) {
      throw Exception('Nama sub kategori wajib diisi');
    }
    if (subKategori.kode.length < 2) {
      throw Exception('Kode sub kategori minimal 2 karakter');
    }
    if (subKategori.nama.length < 3) {
      throw Exception('Nama sub kategori minimal 3 karakter');
    }
  }
}