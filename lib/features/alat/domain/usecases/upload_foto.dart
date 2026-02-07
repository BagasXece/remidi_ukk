import 'dart:typed_data';
import '../repositories/alat_repository.dart';

class UploadFoto {
  final AlatRepository repository;

  UploadFoto(this.repository);

  Future<String> execute(Uint8List imageBytes, String fileName, String alatId) {
    return repository.uploadFoto(imageBytes, fileName, alatId);
  }
}
