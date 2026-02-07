import '../entities/denda_tarif.dart';
import '../repositories/denda_tarif_repository.dart';

class GetDendaTarif {
  final DendaTarifRepository repository;

  GetDendaTarif(this.repository);

  Future<List<DendaTarif>> call() async {
    return await repository.getDendaTarif();
  }
}
