import '../entities/denda_tarif.dart';

abstract class DendaTarifRepository {
  Future<List<DendaTarif>> getDendaTarif();
  Future<DendaTarif> getDendaTarifById(String id);
  Future<List<DendaTarif>> getDendaTarifBySubKategori(String subKategoriId);
  Future<DendaTarif> createDendaTarif(DendaTarif dendaTarif);
  Future<DendaTarif> updateDendaTarif(DendaTarif dendaTarif);
  Future<void> deleteDendaTarif(String id);
}
