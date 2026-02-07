import '../entities/kategori.dart';
import '../entities/sub_kategori.dart';

abstract class KategoriRepository {
  // Kategori
  Future<List<Kategori>> getAllKategori();
  Future<Kategori> getKategoriById(String id);
  Future<Kategori> createKategori(Kategori kategori);
  Future<Kategori> updateKategori(Kategori kategori);
  Future<void> deleteKategori(String id);

  // SubKategori
  Future<List<SubKategori>> getAllSubKategori();
  Future<List<SubKategori>> getSubKategoriByKategoriId(String kategoriId);
  Future<SubKategori> getSubKategoriById(String id);
  Future<SubKategori> createSubKategori(SubKategori subKategori);
  Future<SubKategori> updateSubKategori(SubKategori subKategori);
  Future<void> deleteSubKategori(String id);

  // Combined
  Future<Map<String, dynamic>> getKategoriWithSubKategori();
}
