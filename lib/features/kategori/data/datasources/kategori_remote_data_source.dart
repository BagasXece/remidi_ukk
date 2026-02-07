import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/kategori.dart';
import '../../domain/entities/sub_kategori.dart';
import '../models/kategori_model.dart';
import '../models/sub_kategori_model.dart';

abstract class KategoriRemoteDataSource {
  // Kategori operations
  Future<List<Kategori>> getAllKategori();
  Future<Kategori> getKategoriById(String id);
  Future<Kategori> createKategori(Kategori kategori);
  Future<Kategori> updateKategori(Kategori kategori);
  Future<void> deleteKategori(String id);

  // SubKategori operations
  Future<List<SubKategori>> getAllSubKategori();
  Future<List<SubKategori>> getSubKategoriByKategoriId(String kategoriId);
  Future<SubKategori> getSubKategoriById(String id);
  Future<SubKategori> createSubKategori(SubKategori subKategori);
  Future<SubKategori> updateSubKategori(SubKategori subKategori);
  Future<void> deleteSubKategori(String id);

  // Combined operations
  Future<Map<String, dynamic>> getKategoriWithSubKategori();
}

class KategoriRemoteDataSourceImpl implements KategoriRemoteDataSource {
  final SupabaseClient supabaseClient;

  KategoriRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<List<Kategori>> getAllKategori() async {
    try {
      final response = await supabaseClient
          .from('kategori_alat')
          .select('''
            *,
            sub_kategori_alat!kategori_id (
              id_sub_kategori
            )
          ''')
          .isFilter('deleted_at', null)
          .order('created_at', ascending: false);

      if (response.isEmpty) return [];

      return response.map<Kategori>((json) {
        final subKategoriList = json['sub_kategori_alat'] as List?;
        return KategoriModel.fromJson({
          ...json,
          'sub_kategori_count': subKategoriList?.length ?? 0,
        });
      }).toList();
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to fetch kategori: $e');
    }
  }

  @override
  Future<Kategori> getKategoriById(String id) async {
    try {
      final response = await supabaseClient
          .from('kategori_alat')
          .select('''
            *,
            sub_kategori_alat!kategori_id (
              id_sub_kategori
            )
          ''')
          .eq('id_kategori', id)
          .isFilter('deleted_at', null)
          .single();

      final subKategoriList = response['sub_kategori_alat'] as List?;
      return KategoriModel.fromJson({
        ...response,
        'sub_kategori_count': subKategoriList?.length ?? 0,
      });
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST116') {
        throw Exception('Kategori tidak ditemukan');
      }
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to fetch kategori: $e');
    }
  }

  @override
  Future<Kategori> createKategori(Kategori kategori) async {
    try {
      // Set session context untuk trigger
      await _setSessionContext();

      final kategoriModel = KategoriModel(
        id: '',
        kode: kategori.kode.toUpperCase(),
        nama: kategori.nama,
        createdAt: DateTime.now(),
      );

      final response = await supabaseClient
          .from('kategori_alat')
          .insert(kategoriModel.toCreateJson())
          .select()
          .single();

      return KategoriModel.fromJson({...response, 'sub_kategori_count': 0});
    } on PostgrestException catch (e) {
      if (e.code == '23505') {
        throw Exception('Kode kategori sudah digunakan');
      }
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to create kategori: $e');
    }
  }

  @override
  Future<Kategori> updateKategori(Kategori kategori) async {
    try {
      // Set session context untuk trigger
      await _setSessionContext();

      final kategoriModel = KategoriModel(
        id: kategori.id,
        kode: kategori.kode.toUpperCase(),
        nama: kategori.nama,
        createdAt: kategori.createdAt,
        updatedAt: DateTime.now(),
      );

      final response = await supabaseClient
          .from('kategori_alat')
          .update(kategoriModel.toUpdateJson())
          .eq('id_kategori', kategori.id)
          .select()
          .single();

      return KategoriModel.fromJson({
        ...response,
        'sub_kategori_count': kategori.subKategoriCount,
      });
    } on PostgrestException catch (e) {
      if (e.code == '23505') {
        throw Exception('Kode kategori sudah digunakan');
      }
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to update kategori: $e');
    }
  }

  @override
  Future<void> deleteKategori(String id) async {
    try {
      // Cek apakah kategori memiliki sub kategori
      final subKategori = await getSubKategoriByKategoriId(id);
      if (subKategori.isNotEmpty) {
        throw Exception(
          'Tidak bisa menghapus kategori yang memiliki sub kategori',
        );
      }

      // Soft delete
      await supabaseClient
          .from('kategori_alat')
          .update({'deleted_at': DateTime.now().toIso8601String()})
          .eq('id_kategori', id);
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<SubKategori>> getAllSubKategori() async {
    try {
      final response = await supabaseClient
          .from('sub_kategori_alat')
          .select('''
            *,
            kategori_alat:kategori_id (
              id_kategori,
              kode,
              nama
            ),
            alat!sub_kategori_id (
              id_alat
            )
          ''')
          .isFilter('deleted_at', null)
          .order('created_at', ascending: false);

      if (response.isEmpty) return [];

      return response.map<SubKategori>((json) {
        final kategori = json['kategori_alat'] as Map<String, dynamic>?;
        final alatList = json['alat'] as List?;

        return SubKategoriModel.fromJson({
          ...json,
          'kategori_nama': kategori?['nama'],
          'kategori_kode': kategori?['kode'],
          'alat_count': alatList?.length ?? 0,
        });
      }).toList();
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to fetch sub kategori: $e');
    }
  }

  @override
  Future<List<SubKategori>> getSubKategoriByKategoriId(
    String kategoriId,
  ) async {
    try {
      final response = await supabaseClient
          .from('sub_kategori_alat')
          .select('''
            *,
            kategori_alat:kategori_id (
              id_kategori,
              kode,
              nama
            ),
            alat:sub_kategori_id (
              id_alat
            )
          ''')
          .eq('kategori_id', kategoriId)
          .isFilter('deleted_at', null)
          .order('kode', ascending: true);

      if (response.isEmpty) return [];

      return response.map<SubKategori>((json) {
        final kategori = json['kategori_alat'] as Map<String, dynamic>?;
        final alatList = json['alat'] as List?;

        return SubKategoriModel.fromJson({
          ...json,
          'kategori_nama': kategori?['nama'],
          'kategori_kode': kategori?['kode'],
          'alat_count': alatList?.length ?? 0,
        });
      }).toList();
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to fetch sub kategori: $e');
    }
  }

  @override
  Future<SubKategori> getSubKategoriById(String id) async {
    try {
      final response = await supabaseClient
          .from('sub_kategori_alat')
          .select('''
            *,
            kategori_alat:kategori_id (
              id_kategori,
              kode,
              nama
            ),
            alat:sub_kategori_id (
              id_alat
            )
          ''')
          .eq('id_sub_kategori', id)
          .isFilter('deleted_at', null)
          .single();

      final kategori = response['kategori_alat'] as Map<String, dynamic>?;
      final alatList = response['alat'] as List?;

      return SubKategoriModel.fromJson({
        ...response,
        'kategori_nama': kategori?['nama'],
        'kategori_kode': kategori?['kode'],
        'alat_count': alatList?.length ?? 0,
      });
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST116') {
        throw Exception('Sub kategori tidak ditemukan');
      }
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to fetch sub kategori: $e');
    }
  }

  @override
  Future<SubKategori> createSubKategori(SubKategori subKategori) async {
    try {
      // Set session context untuk trigger
      await _setSessionContext();

      final subKategoriModel = SubKategoriModel(
        id: '',
        kategoriId: subKategori.kategoriId,
        kode: subKategori.kode.toUpperCase(),
        nama: subKategori.nama,
        createdAt: DateTime.now(),
      );

      final response = await supabaseClient
          .from('sub_kategori_alat')
          .insert(subKategoriModel.toCreateJson())
          .select('''
            *,
            kategori_alat:kategori_id (
              id_kategori,
              kode,
              nama
            )
          ''')
          .single();

      final kategori = response['kategori_alat'] as Map<String, dynamic>?;

      return SubKategoriModel.fromJson({
        ...response,
        'kategori_nama': kategori?['nama'],
        'kategori_kode': kategori?['kode'],
        'alat_count': 0,
      });
    } on PostgrestException catch (e) {
      if (e.code == '23505') {
        throw Exception('Kode sub kategori sudah digunakan untuk kategori ini');
      }
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to create sub kategori: $e');
    }
  }

  @override
  Future<SubKategori> updateSubKategori(SubKategori subKategori) async {
    try {
      // Set session context untuk trigger
      await _setSessionContext();

      final subKategoriModel = SubKategoriModel(
        id: subKategori.id,
        kategoriId: subKategori.kategoriId,
        kode: subKategori.kode.toUpperCase(),
        nama: subKategori.nama,
        createdAt: subKategori.createdAt,
        updatedAt: DateTime.now(),
      );

      final response = await supabaseClient
          .from('sub_kategori_alat')
          .update(subKategoriModel.toUpdateJson())
          .eq('id_sub_kategori', subKategori.id)
          .select('''
            *,
            kategori_alat:kategori_id (
              id_kategori,
              kode,
              nama
            )
          ''')
          .single();

      final kategori = response['kategori_alat'] as Map<String, dynamic>?;

      return SubKategoriModel.fromJson({
        ...response,
        'kategori_nama': kategori?['nama'],
        'kategori_kode': kategori?['kode'],
        'alat_count': subKategori.alatCount,
      });
    } on PostgrestException catch (e) {
      if (e.code == '23505') {
        throw Exception('Kode sub kategori sudah digunakan untuk kategori ini');
      }
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to update sub kategori: $e');
    }
  }

  @override
  Future<void> deleteSubKategori(String id) async {
    try {
      // Cek apakah sub kategori memiliki alat
      final subKategori = await getSubKategoriById(id);
      if (subKategori.hasAlat) {
        throw Exception('Tidak bisa menghapus sub kategori yang memiliki alat');
      }

      // Soft delete
      await supabaseClient
          .from('sub_kategori_alat')
          .update({'deleted_at': DateTime.now().toIso8601String()})
          .eq('id_sub_kategori', id);
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> getKategoriWithSubKategori() async {
    try {
      final kategoriList = await getAllKategori();
      final subKategoriList = await getAllSubKategori();

      return {'kategori': kategoriList, 'subKategori': subKategoriList};
    } catch (e) {
      throw Exception('Failed to fetch combined data: $e');
    }
  }

  Future<void> _setSessionContext() async {
    try {
      final user = supabaseClient.auth.currentUser;
      if (user != null) {
        await supabaseClient.rpc(
          'set_config',
          params: {
            'config_name': 'app.current_user_id',
            'config_value': user.id,
          },
        );
      }
    } catch (e) {
      print('Failed to set session context: $e');
    }
  }
}
