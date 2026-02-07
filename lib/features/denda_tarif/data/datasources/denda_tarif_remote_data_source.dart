import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/denda_tarif_model.dart';

abstract class DendaTarifRemoteDataSource {
  Future<List<DendaTarifModel>> getDendaTarif();
  Future<DendaTarifModel> createDendaTarif(DendaTarifModel model);
  Future<DendaTarifModel> updateDendaTarif(DendaTarifModel model);
  Future<void> deleteDendaTarif(String id);
}

class DendaTarifRemoteDataSourceImpl implements DendaTarifRemoteDataSource {
  final SupabaseClient supabaseClient;

  DendaTarifRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<List<DendaTarifModel>> getDendaTarif() async {
    final response = await supabaseClient
        .from('denda_tarif')
        .select('''
          *,
          sub_kategori_alat!inner(
            nama,
            kategori_alat!inner(
              nama
            )
          )
        ''')
        .isFilter('deleted_at', null)
        .order('id_denda_tarif', ascending: false);

    return (response as List)
        .map((json) => DendaTarifModel.fromJson(json))
        .toList();
  }

  @override
  Future<DendaTarifModel> createDendaTarif(DendaTarifModel model) async {
    final response = await supabaseClient
        .from('denda_tarif')
        .insert(model.toCreateJson())
        .select('''
          *,
          sub_kategori_alat!inner(
            nama,
            kategori_alat!inner(
              nama
            )
          )
        ''')
        .single();

    return DendaTarifModel.fromJson(response);
  }

  @override
  Future<DendaTarifModel> updateDendaTarif(DendaTarifModel model) async {
    final response = await supabaseClient
        .from('denda_tarif')
        .update(model.toJson())
        .eq('id_denda_tarif', model.id)
        .select('''
          *,
          sub_kategori_alat!inner(
            nama,
            kategori_alat!inner(
              nama
            )
          )
        ''')
        .single();

    return DendaTarifModel.fromJson(response);
  }

  @override
  Future<void> deleteDendaTarif(String id) async {
    await supabaseClient
        .from('denda_tarif')
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id_denda_tarif', id);
  }
}
