import '../repositories/denda_tarif_repository.dart';

class DeleteDendaTarif {
  final DendaTarifRepository repository;

  DeleteDendaTarif(this.repository);

  Future<void> call(String id) async {
    if (id.isEmpty) {
      throw Exception('ID tidak valid');
    }

    return await repository.deleteDendaTarif(id);
  }
}
