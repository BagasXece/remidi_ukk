import '../entities/denda_tarif.dart';
import '../repositories/denda_tarif_repository.dart';

class UpdateDendaTarif {
  final DendaTarifRepository repository;

  UpdateDendaTarif(this.repository);

  Future<DendaTarif> call(DendaTarif dendaTarif) async {
    // Validation
    if (dendaTarif.tarif <= 0) {
      throw Exception('Tarif harus lebih besar dari 0');
    }

    if (dendaTarif.subKategoriId.isEmpty) {
      throw Exception('Sub kategori harus dipilih');
    }

    return await repository.updateDendaTarif(dendaTarif);
  }
}
