import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/alat.dart';
import '../dtos/alat_dto.dart';

abstract class AlatRemoteDataSource {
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

class AlatRemoteDataSourceImpl implements AlatRemoteDataSource {
  final SupabaseClient supabaseClient;

  AlatRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<List<Alat>> getAllAlat() async {
    try {
      final response = await supabaseClient
          .from('alat')
          .select('''
            *,
            sub_kategori_alat:sub_kategori_id (
              id_sub_kategori,
              kode,
              nama,
              kategori_alat:kategori_id (
                id_kategori,
                kode,
                nama
              )
            )
          ''')
          .isFilter('deleted_at', null)
          .order('created_at', ascending: false);

      if (response.isEmpty) return [];

      return response.map<Alat>((json) {
        final subKategori = json['sub_kategori_alat'] as Map<String, dynamic>?;
        final kategori = subKategori?['kategori_alat'] as Map<String, dynamic>?;

        final mappedJson = {
          ...json,
          'sub_kategori_nama': subKategori?['nama'],
          'kategori_nama': kategori?['nama'],
        };

        return AlatDto.fromJson(mappedJson).toModel();
      }).toList();
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to fetch alat: $e');
    }
  }

  @override
  Future<Alat> getAlatById(String id) async {
    try {
      final response = await supabaseClient
          .from('alat')
          .select('''
            *,
            sub_kategori_alat:sub_kategori_id (
              id_sub_kategori,
              kode,
              nama,
              kategori_alat:kategori_id (
                id_kategori,
                kode,
                nama
              )
            )
          ''')
          .eq('id_alat', id)
          .isFilter('deleted_at', null)
          .single();

      final subKategori =
          response['sub_kategori_alat'] as Map<String, dynamic>?;
      final kategori = subKategori?['kategori_alat'] as Map<String, dynamic>?;

      final mappedJson = {
        ...response,
        'sub_kategori_nama': subKategori?['nama'],
        'kategori_nama': kategori?['nama'],
      };

      return AlatDto.fromJson(mappedJson).toModel();
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST116') {
        throw Exception('Alat tidak ditemukan');
      }
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to fetch alat: $e');
    }
  }

  @override
  Future<Alat> createAlat(Alat alat) async {
    try {
      // Set session context untuk trigger
      await _setSessionContext();

      final response = await supabaseClient
          .from('alat')
          .insert(AlatDto.fromEntity(alat).toCreateJson())
          .select('''
            *,
            sub_kategori_alat:sub_kategori_id (
              id_sub_kategori,
              kode,
              nama,
              kategori_alat:kategori_id (
                id_kategori,
                kode,
                nama
              )
            )
          ''')
          .single();

      final subKategori =
          response['sub_kategori_alat'] as Map<String, dynamic>?;
      final kategori = subKategori?['kategori_alat'] as Map<String, dynamic>?;

      final mappedJson = {
        ...response,
        'sub_kategori_nama': subKategori?['nama'],
        'kategori_nama': kategori?['nama'],
      };

      return AlatDto.fromJson(mappedJson).toModel();
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to create alat: $e');
    }
  }

  @override
  Future<List<Alat>> createBulkAlat(List<Alat> alats) async {
    try {
      // Set session context untuk trigger
      await _setSessionContext();

      final response = await supabaseClient
          .from('alat')
          .insert(
            alats.map((a) => AlatDto.fromEntity(a).toCreateJson()).toList(),
          )
          .select('''
            *,
            sub_kategori_alat:sub_kategori_id (
              id_sub_kategori,
              kode,
              nama,
              kategori_alat:kategori_id (
                id_kategori,
                kode,
                nama
              )
            )
          ''');

      return response.map<Alat>((json) {
        final subKategori = json['sub_kategori_alat'] as Map<String, dynamic>?;
        final kategori = subKategori?['kategori_alat'] as Map<String, dynamic>?;

        final mappedJson = {
          ...json,
          'sub_kategori_nama': subKategori?['nama'],
          'kategori_nama': kategori?['nama'],
        };

        return AlatDto.fromJson(mappedJson).toModel();
      }).toList();
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to create bulk alat: $e');
    }
  }

  @override
  Future<Alat> updateAlat(Alat alat) async {
    try {
      // Set session context untuk trigger
      await _setSessionContext();

      final response = await supabaseClient
          .from('alat')
          .update(AlatDto.fromEntity(alat).toUpdateJson())
          .eq('id_alat', alat.id)
          .select('''
            *,
            sub_kategori_alat:sub_kategori_id (
              id_sub_kategori,
              kode,
              nama,
              kategori_alat:kategori_id (
                id_kategori,
                kode,
                nama
              )
            )
          ''')
          .single();

      final subKategori =
          response['sub_kategori_alat'] as Map<String, dynamic>?;
      final kategori = subKategori?['kategori_alat'] as Map<String, dynamic>?;

      final mappedJson = {
        ...response,
        'sub_kategori_nama': subKategori?['nama'],
        'kategori_nama': kategori?['nama'],
      };

      return AlatDto.fromJson(mappedJson).toModel();
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to update alat: $e');
    }
  }

  @override
  Future<void> deleteAlat(String id) async {
    try {
      // Set session context untuk trigger
      await _setSessionContext();

      final user = supabaseClient.auth.currentUser;

      // Soft delete dengan mengupdate deleted_at
      // Sesuai dengan protocol: status harus tidak_tersedia
      // Untuk menghindari chk_alat_status_kondisi_final, kondisi diubah ke rusak
      await supabaseClient
          .from('alat')
          .update({
            'deleted_at': DateTime.now().toIso8601String(),
            'status': 'tidak_tersedia',
            'kondisi': 'rusak',
            'deleted_by': user?.id,
          })
          .eq('id_alat', id);
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to delete alat: $e');
    }
  }

  @override
  Future<String> uploadFoto(
    Uint8List imageBytes,
    String fileName,
    String alatId,
  ) async {
    try {
      final filePath = 'gambar_alat/$fileName';
      final extension = fileName.split('.').last.toLowerCase();
      String contentType = 'image/jpeg'; // Default
      if (extension == 'png') {
        contentType = 'image/png';
      } else if (extension == 'gif') {
        contentType = 'image/gif';
      } else if (extension == 'webp') {
        contentType = 'image/webp';
      }

      // Upload ke Supabase Storage menggunakan uploadBinary (mendukung Web)
      await supabaseClient.storage
          .from('image_bucket')
          .uploadBinary(
            filePath,
            imageBytes,
            fileOptions: FileOptions(contentType: contentType, upsert: true),
          );

      // Dapatkan URL publik
      final url = supabaseClient.storage
          .from('image_bucket')
          .getPublicUrl(filePath);

      return url;
    } catch (e) {
      throw Exception('Failed to upload image: $e');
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
      // Tidak fatal, hanya untuk logging
      print('Failed to set session context: $e');
    }
  }
}
