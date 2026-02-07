import 'package:peminjaman_alat_app/features/peminjaman/domain/entities/peminjaman_status.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../alat/domain/entities/alat.dart';
import '../../domain/entities/peminjaman.dart';
import '../../domain/entities/peminjaman_item.dart';
import '../models/peminjaman_model.dart';
import 'package:peminjaman_alat_app/models/user_model.dart';

abstract class PeminjamanRemoteDataSource {
  // Peminjaman operations
  Future<List<Peminjaman>> getAllPeminjaman();
  Future<Peminjaman> getPeminjamanById(String id);
  Future<Peminjaman> createPeminjaman(Peminjaman peminjaman);
  Future<Peminjaman> updatePeminjaman(Peminjaman peminjaman);
  Future<void> deletePeminjaman(String id);

  // Peminjaman Item operations
  Future<PeminjamanItem> addPeminjamanItem(PeminjamanItem item);
  Future<void> removePeminjamanItem(String id);

  // Status operations
  Future<Peminjaman> updatePeminjamanStatus(
    String id,
    PeminjamanStatus status,
    String userId,
  );
  Future<PeminjamanItem> updateItemStatus(
    String itemId,
    PeminjamanItemStatus status,
  );

  // Lookup operations
  Future<List<AppUser>> searchUsers(String query);
  Future<List<Alat>> searchAvailableAlat(String query);
  Future<bool> checkAlatAvailability(String alatId);

  // Dashboard operations
  Future<Map<String, dynamic>> getPeminjamanStats();
}

class PeminjamanRemoteDataSourceImpl implements PeminjamanRemoteDataSource {
  final SupabaseClient supabaseClient;

  PeminjamanRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<bool> checkAlatAvailability(String alatId) async {
    try {
      final response = await supabaseClient
          .from('alat')
          .select('status')
          .eq('id_alat', alatId)
          .single();

      return response['status'] == 'tersedia';
    } catch (e) {
      return false; // Assume unavailable on error
    }
  }

  @override
  Future<List<Peminjaman>> getAllPeminjaman() async {
    try {
      final response = await supabaseClient
          .from('peminjaman')
          .select('''
            *,
            peminjam:app_users!peminjam_id (
              id_user,
              email,
              display_name
            ),
            items:peminjaman_item(
              id_peminjaman_item,
              alat_id,
              alat:alat_id(
                id_alat,
                kode,
                nama,
                sub_kategori_alat:sub_kategori_id(
                  id_sub_kategori,
                  nama,
                  kategori_alat:kategori_id(
                    id_kategori,
                    nama
                  )
                )
              ),
              jatuh_tempo,
              status,
              created_at,
              updated_at,
              perpanjangan_ke
            ),
            petugas:app_users!disetujui_oleh (
              id_user,
              display_name
            )
          ''')
          .isFilter('deleted_at', null)
          .order('created_at', ascending: false);

      if (response.isEmpty) return [];

      return response.map<Peminjaman>((json) {
        final peminjam = json['peminjam'] as Map<String, dynamic>?;
        final petugas = json['petugas'] as Map<String, dynamic>?;
        final items = json['items'] as List<dynamic>?;

        final itemModels =
            items?.map((item) {
              final alat = item['alat'] as Map<String, dynamic>?;
              final subKategori =
                  alat?['sub_kategori_alat'] as Map<String, dynamic>?;
              final kategori =
                  subKategori?['kategori_alat'] as Map<String, dynamic>?;

              return PeminjamanItemModel.fromJson({
                ...item,
                'alat_kode': alat?['kode'],
                'alat_nama': alat?['nama'],
                'sub_kategori_nama': subKategori?['nama'],
                'kategori_nama': kategori?['nama'],
              });
            }).toList() ??
            [];

        return PeminjamanModel.fromJson({
          ...json,
          'peminjam_nama': peminjam?['display_name'],
          'peminjam_email': peminjam?['email'],
          'disetujui_oleh_nama': petugas?['display_name'],
          'items': itemModels,
        });
      }).toList();
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to fetch peminjaman: $e');
    }
  }

  @override
  Future<Peminjaman> getPeminjamanById(String id) async {
    try {
      final response = await supabaseClient
          .from('peminjaman')
          .select('''
            *,
            peminjam:app_users!peminjam_id(
              id_user,
              email,
              display_name
            ),
            items:peminjaman_item(
              id_peminjaman_item,
              alat_id,
              alat:alat_id(
                id_alat,
                kode,
                nama,
                sub_kategori_alat:sub_kategori_id(
                  id_sub_kategori,
                  nama,
                  kategori_alat:kategori_id(
                    id_kategori,
                    nama
                  )
                )
              ),
              jatuh_tempo,
              status,
              created_at,
              updated_at,
              perpanjangan_ke,
            ),
            petugas:app_users!disetujui_oleh (
              id_user,
              display_name
            )
          ''')
          .eq('id_peminjaman', id)
          .isFilter('deleted_at', null)
          .single();

      final peminjam = response['peminjam'] as Map<String, dynamic>?;
      final petugas = response['petugas'] as Map<String, dynamic>?;
      final items = response['items'] as List<dynamic>?;

      final itemModels =
          items?.map((item) {
            final alat = item['alat'] as Map<String, dynamic>?;
            final subKategori =
                alat?['sub_kategori_alat'] as Map<String, dynamic>?;
            final kategori =
                subKategori?['kategori_alat'] as Map<String, dynamic>?;

            return PeminjamanItemModel.fromJson({
              ...item,
              'alat_kode': alat?['kode'],
              'alat_nama': alat?['nama'],
              'sub_kategori_nama': subKategori?['nama'],
              'kategori_nama': kategori?['nama'],
            });
          }).toList() ??
          [];

      return PeminjamanModel.fromJson({
        ...response,
        'peminjam_nama': peminjam?['display_name'],
        'peminjam_email': peminjam?['email'],
        'disetujui_oleh_nama': petugas?['display_name'],
        'items': itemModels,
      });
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST116') {
        throw Exception('Peminjaman tidak ditemukan');
      }
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to fetch peminjaman: $e');
    }
  }

  @override
  Future<Peminjaman> createPeminjaman(Peminjaman peminjaman) async {
    try {
      // Set session context untuk trigger
      await _setSessionContext();

      // Gunakan stored procedure untuk membuat peminjaman
      final result = await supabaseClient.rpc(
        'sp_buat_peminjaman',
        params: {'p_peminjam_id': peminjaman.peminjamId},
      );

      if (result == null || result.isEmpty) {
        throw Exception('Gagal membuat peminjaman');
      }

      // Ambil peminjaman yang baru dibuat
      return await getPeminjamanById(result['p_peminjaman_id']);
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to create peminjaman: $e');
    }
  }

  @override
  Future<Peminjaman> updatePeminjaman(Peminjaman peminjaman) async {
    try {
      // Set session context untuk trigger
      await _setSessionContext();

      final peminjamanModel = PeminjamanModel(
        id: peminjaman.id,
        kodePeminjaman: peminjaman.kodePeminjaman,
        peminjamId: peminjaman.peminjamId,
        peminjamNama: peminjaman.peminjamNama,
        peminjamEmail: peminjaman.peminjamEmail,
        status: peminjaman.status,
        disetujuiOleh: peminjaman.disetujuiOleh,
        disetujuiOlehNama: peminjaman.disetujuiOlehNama,
        disetujuiPada: peminjaman.disetujuiPada,
        createdAt: peminjaman.createdAt,
        updatedAt: DateTime.now(),
        version: peminjaman.version,
      );

      final response = await supabaseClient
          .from('peminjaman')
          .update(peminjamanModel.toJson())
          .eq('id_peminjaman', peminjaman.id)
          .select('''
            *,
            peminjam:app_users!peminjam_id (
              id_user,
              email,
              display_name
            ),
            petugas:app_users!disetujui_oleh (
              id_user,
              display_name
            )
          ''')
          .single();

      final peminjam = response['peminjam'] as Map<String, dynamic>?;
      final petugas = response['petugas'] as Map<String, dynamic>?;

      return PeminjamanModel.fromJson({
        ...response,
        'peminjam_nama': peminjam?['display_name'],
        'peminjam_email': peminjam?['email'],
        'disetujui_oleh_nama': petugas?['display_name'],
      });
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to update peminjaman: $e');
    }
  }

  @override
  Future<void> deletePeminjaman(String id) async {
    try {
      // Cek apakah peminjaman bisa dihapus
      final peminjaman = await getPeminjamanById(id);

      if (!peminjaman.status.canDelete) {
        throw Exception(
          'Tidak bisa menghapus peminjaman dengan status ${peminjaman.status.displayName}',
        );
      }

      // Soft delete
      await supabaseClient
          .from('peminjaman')
          .update({
            'deleted_at': DateTime.now().toIso8601String(),
            'status': 'dibatalkan',
          })
          .eq('id_peminjaman', id);
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<PeminjamanItem> addPeminjamanItem(PeminjamanItem item) async {
    try {
      // Gunakan stored procedure untuk menambah item
      final result = await supabaseClient.rpc(
        'sp_tambah_peminjaman_item',
        params: {
          'p_peminjaman_id': item.peminjamanId,
          'p_alat_id': item.alatId,
          'p_jatuh_tempo': item.jatuhTempo.toIso8601String(),
        },
      );

      if (result == null || result['p_status'] != 'success') {
        throw Exception(result?['p_message'] ?? 'Gagal menambah item');
      }

      // Ambil item yang baru ditambahkan
      return await _getItemByAlatAndPeminjaman(item.alatId, item.peminjamanId);
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to add peminjaman item: $e');
    }
  }

  @override
  Future<void> removePeminjamanItem(String id) async {
    try {
      // Cek status item
      final item = await supabaseClient
          .from('peminjaman_item')
          .select()
          .eq('id_peminjaman_item', id)
          .single();

      if (item['status'] != 'menunggu') {
        throw Exception(
          'Tidak bisa menghapus item dengan status ${item['status']}',
        );
      }

      await supabaseClient
          .from('peminjaman_item')
          .delete()
          .eq('id_peminjaman_item', id);
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Peminjaman> updatePeminjamanStatus(
    String id,
    PeminjamanStatus status,
    String userId,
  ) async {
    try {
      // Gunakan stored procedure untuk update status
      String procedureName;
      switch (status) {
        case PeminjamanStatus.disetujui:
          procedureName = 'sp_approve_peminjaman';
          break;
        case PeminjamanStatus.ditolak:
          // Update langsung ke tabel
          await supabaseClient
              .from('peminjaman')
              .update({
                'status': 'ditolak',
                'updated_at': DateTime.now().toIso8601String(),
              })
              .eq('id_peminjaman', id);
          return await getPeminjamanById(id);
        case PeminjamanStatus.dibatalkan:
          // Update langsung ke tabel
          await supabaseClient
              .from('peminjaman')
              .update({
                'status': 'dibatalkan',
                'updated_at': DateTime.now().toIso8601String(),
              })
              .eq('id_peminjaman', id);
          return await getPeminjamanById(id);
        case PeminjamanStatus.selesai:
          // Cek apakah semua item sudah dikembalikan
          final peminjaman = await getPeminjamanById(id);
          if (peminjaman.itemsDikembalikan != peminjaman.totalItems) {
            throw Exception(
              'Tidak bisa menyelesaikan peminjaman, masih ada item yang belum dikembalikan',
            );
          }

          await supabaseClient
              .from('peminjaman')
              .update({
                'status': 'selesai',
                'updated_at': DateTime.now().toIso8601String(),
              })
              .eq('id_peminjaman', id);
          return await getPeminjamanById(id);
        default:
          throw Exception('Status tidak valid');
      }

      final result = await supabaseClient.rpc(
        procedureName,
        params: {'p_peminjaman_id': id, 'p_petugas_id': userId},
      );

      if (result == null || result['p_status'] != 'success') {
        throw Exception(result?['p_message'] ?? 'Gagal update status');
      }

      return await getPeminjamanById(id);
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to update peminjaman status: $e');
    }
  }

  @override
  Future<PeminjamanItem> updateItemStatus(
    String itemId,
    PeminjamanItemStatus status,
  ) async {
    try {
      final newStatus = _itemStatusToString(status);

      await supabaseClient
          .from('peminjaman_item')
          .update({
            'status': newStatus,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id_peminjaman_item', itemId);

      // Ambil item yang diupdate
      final response = await supabaseClient
          .from('peminjaman_item')
          .select('''
            *,
            alat:alat_id(
              id_alat,
              kode,
              nama,
              sub_kategori_alat:sub_kategori_id(
                id_sub_kategori,
                nama,
                kategori_alat:kategori_id(
                  id_kategori,
                  nama
                )
              )
            )
          ''')
          .eq('id_peminjaman_item', itemId)
          .single();

      final alat = response['alat'] as Map<String, dynamic>?;
      final subKategori = alat?['sub_kategori_alat'] as Map<String, dynamic>?;
      final kategori = subKategori?['kategori_alat'] as Map<String, dynamic>?;

      return PeminjamanItemModel.fromJson({
        ...response,
        'alat_kode': alat?['kode'],
        'alat_nama': alat?['nama'],
        'sub_kategori_nama': subKategori?['nama'],
        'kategori_nama': kategori?['nama'],
      });
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to update item status: $e');
    }
  }

  @override
  Future<List<AppUser>> searchUsers(String query) async {
    try {
      final response = await supabaseClient
          .from('app_users')
          .select('id_user, email, display_name, role, status, created_at')
          .or('email.ilike.%$query%,display_name.ilike.%$query%')
          .eq('status', 'aktif')
          .isFilter('deleted_at', null)
          .limit(20);

      return response.map<AppUser>((json) => AppUser.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to search users: $e');
    }
  }

  @override
  Future<List<Alat>> searchAvailableAlat(String query) async {
    try {
      final response = await supabaseClient
          .from('alat')
          .select('''
            id_alat,
            kode,
            nama,
            kondisi,
            status,
            sub_kategori_alat:sub_kategori_id(
              id_sub_kategori,
              nama,
              kategori_alat:kategori_id(
                id_kategori,
                nama
              )
            )
          ''')
          .or('kode.ilike.%$query%,nama.ilike.%$query%')
          .eq('status', 'tersedia')
          .eq('kondisi', 'baik')
          .isFilter('deleted_at', null)
          .limit(20);

      return response.map<Alat>((json) {
        final subKategori = json['sub_kategori_alat'] as Map<String, dynamic>?;
        final kategori = subKategori?['kategori_alat'] as Map<String, dynamic>?;

        return Alat(
          id: json['id_alat'],
          kode: json['kode'],
          nama: json['nama'],
          subKategoriId: '',
          kondisi: KondisiAlat.baik,
          status: StatusAlat.tersedia,
          hargaPerkiraan: 0,
          subKategoriNama: subKategori?['nama'],
          kategoriNama: kategori?['nama'],
          createdAt: DateTime.now(),
        );
      }).toList();
    } catch (e) {
      throw Exception('Failed to search alat: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> getPeminjamanStats() async {
    try {
      final response = await supabaseClient
          .from('v_dashboard_operasional')
          .select()
          .single();

      return {
        'menunggu': response['peminjaman_menunggu'] ?? 0,
        'disetujui': response['peminjaman_aktif'] ?? 0,
        'ditolak': response['peminjaman_ditolak_30hari'] ?? 0,
        'dibatalkan': response['peminjaman_dibatalkan_30hari'] ?? 0,
        'selesai': 0, // Harus dihitung manual
        'keterlambatan': response['keterlambatan_aktif'] ?? 0,
      };
    } catch (e) {
      return {
        'menunggu': 0,
        'disetujui': 0,
        'ditolak': 0,
        'dibatalkan': 0,
        'selesai': 0,
        'keterlambatan': 0,
      };
    }
  }

  Future<PeminjamanItem> _getItemByAlatAndPeminjaman(
    String alatId,
    String peminjamanId,
  ) async {
    final response = await supabaseClient
        .from('peminjaman_item')
        .select('''
          *,
          alat:alat_id(
            id_alat,
            kode,
            nama,
            sub_kategori_alat:sub_kategori_id(
              id_sub_kategori,
              nama,
              kategori_alat:kategori_id(
                id_kategori,
                nama
              )
            )
          )
        ''')
        .eq('alat_id', alatId)
        .eq('peminjaman_id', peminjamanId)
        .single();

    final alat = response['alat'] as Map<String, dynamic>?;
    final subKategori = alat?['sub_kategori_alat'] as Map<String, dynamic>?;
    final kategori = subKategori?['kategori_alat'] as Map<String, dynamic>?;

    return PeminjamanItemModel.fromJson({
      ...response,
      'alat_kode': alat?['kode'],
      'alat_nama': alat?['nama'],
      'sub_kategori_nama': subKategori?['nama'],
      'kategori_nama': kategori?['nama'],
    });
  }

  String _itemStatusToString(PeminjamanItemStatus status) {
    switch (status) {
      case PeminjamanItemStatus.dipinjam:
        return 'dipinjam';
      case PeminjamanItemStatus.dikembalikan:
        return 'dikembalikan';
      case PeminjamanItemStatus.dibatalkan:
        return 'dibatalkan';
      default:
        return 'menunggu';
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
