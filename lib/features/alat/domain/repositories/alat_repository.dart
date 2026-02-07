import 'dart:typed_data';
import '../entities/alat.dart';

abstract class AlatRepository {
  Future<List<Alat>> getAllAlat();
  Future<Alat> getAlatById(String id);
  Future<Alat> createAlat(Alat alat);
  Future<List<Alat>> createBulkAlat(List<Alat> alats);
  Future<Alat> updateAlat(Alat alat);
  Future<void> deleteAlat(String id);
  Future<String> uploadFoto(
    Uint8List imageBytes,
    String fileName,
    String alatId,
  );
}
