import 'package:peminjaman_alat_app/config/supabase_config.dart';
import 'package:peminjaman_alat_app/models/user_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/persetujuan_model.dart';
import 'package:peminjaman_alat_app/features/peminjaman/domain/entities/peminjaman_status.dart';

class PersetujuanRepository {
  final SupabaseClient _supabase = SupabaseConfig.client;

  Future<List<PeminjamanDetail>> getPeminjamanMenunggu() async {
    try {
      final response = await _supabase
          .from('v_peminjaman_aktif_detail')
          .select()
          .eq('status_peminjaman', 'menunggu')
          .order('tanggal_pengajuan', ascending: false);

      if (response.isEmpty) return [];

      // Konversi ke list PeminjamanDetail
      final List<PeminjamanDetail> result = [];

      for (var peminjaman in response) {
        // Ambil detail items untuk peminjaman ini
        final itemsResponse = await _supabase
            .from('v_keterlambatan_detail')
            .select()
            .eq('peminjaman_id', peminjaman['id_peminjaman']);

        final items = itemsResponse
            .map((item) => PeminjamanItemDetail.fromJson(item))
            .toList();

        // Buat objek peminjam
        final peminjam = AppUser(
          id: peminjaman['peminjam_id'],
          email: peminjaman['email_peminjam'],
          displayName: peminjaman['nama_peminjam'],
          role: UserRole.peminjam,
          status: UserStatus.aktif,
          createdAt: DateTime.now(),
        );

        final detail = PeminjamanDetail(
          id: peminjaman['id_peminjaman'],
          kodePeminjaman: peminjaman['kode_peminjaman'],
          peminjam: peminjam,
          status: PeminjamanStatus.menunggu,
          disetujuiOleh: peminjaman['disetujui_oleh'],
          disetujuiPada: peminjaman['tanggal_disetujui'] != null
              ? DateTime.parse(peminjaman['tanggal_disetujui'])
              : null,
          createdAt: DateTime.parse(peminjaman['tanggal_pengajuan']),
          items: items,
        );

        result.add(detail);
      }

      return result;
    } catch (e) {
      throw Exception('Gagal memuat peminjaman menunggu: ${e.toString()}');
    }
  }

  Future<ApprovalStats> getApprovalStats() async {
    try {
      // Hitung jumlah peminjaman per status untuk hari ini
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);

      final menunggu = await _supabase
          .from('peminjaman')
          .count(CountOption.exact)
          .eq('status', 'menunggu')
          .gte('created_at', startOfDay.toIso8601String())
          .isFilter('deleted_at', null);

      final disetujui = await _supabase
          .from('peminjaman')
          .count(CountOption.exact)
          .eq('status', 'disetujui')
          .gte('created_at', startOfDay.toIso8601String())
          .isFilter('deleted_at', null);

      final ditolak = await _supabase
          .from('peminjaman')
          .count(CountOption.exact)
          .eq('status', 'ditolak')
          .gte('created_at', startOfDay.toIso8601String())
          .isFilter('deleted_at', null);

      final selesai = await _supabase
          .from('peminjaman')
          .count(CountOption.exact)
          .eq('status', 'selesai')
          .gte('created_at', startOfDay.toIso8601String())
          .isFilter('deleted_at', null);

      return ApprovalStats(
        totalMenunggu: menunggu,
        totalDisetujui: disetujui,
        totalDitolak: ditolak,
        totalSelesai: selesai,
      );
    } catch (e) {
      return const ApprovalStats(
        totalMenunggu: 0,
        totalDisetujui: 0,
        totalDitolak: 0,
        totalSelesai: 0,
      );
    }
  }

  Future<void> approvePeminjaman({
    required String peminjamanId,
    required String petugasId,
  }) async {
    try {
      // Validasi: cek apakah peminjaman masih menunggu
      final peminjaman = await _supabase
          .from('peminjaman')
          .select('status')
          .eq('id_peminjaman', peminjamanId)
          .single();

      if (peminjaman['status'] != 'menunggu') {
        throw Exception('Peminjaman sudah diproses sebelumnya');
      }

      // Validasi: cek apakah semua alat masih tersedia
      final items = await _supabase
          .from('peminjaman_item')
          .select('alat_id, status')
          .eq('peminjaman_id', peminjamanId);

      for (var item in items) {
        final alat = await _supabase
            .from('alat')
            .select('status')
            .eq('id_alat', item['alat_id'])
            .single();

        if (alat['status'] != 'dipesan') {
          throw Exception(
            'Salah satu alat tidak dalam status dipesan. Alat mungkin sudah dipinjam atau status berubah.',
          );
        }
      }

      // Set session context untuk trigger
      await _setSessionContext(petugasId);

      // Panggil stored procedure untuk approve
      final result = await _supabase.rpc(
        'sp_approve_peminjaman',
        params: {'p_peminjaman_id': peminjamanId, 'p_petugas_id': petugasId},
      );

      final status = result['p_status'];
      final message = result['p_message'];

      if (status != 'success') {
        throw Exception('Gagal menyetujui peminjaman: $message');
      }

      // Log aktivitas
      await _logActivity(
        petugasId,
        'APPROVE_PEMINJAMAN',
        'peminjaman',
        peminjamanId,
        {
          'action': 'approve',
          'peminjaman_id': peminjamanId,
          'items_count': items.length,
        },
      );
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Gagal menyetujui peminjaman: ${e.toString()}');
    }
  }

  Future<void> rejectPeminjaman({
    required String peminjamanId,
    required String petugasId,
    required String alasan,
  }) async {
    try {
      // Validasi: cek apakah peminjaman masih menunggu
      final peminjaman = await _supabase
          .from('peminjaman')
          .select('status')
          .eq('id_peminjaman', peminjamanId)
          .single();

      if (peminjaman['status'] != 'menunggu') {
        throw Exception('Peminjaman sudah diproses sebelumnya');
      }

      // Set session context untuk trigger
      await _setSessionContext(petugasId);

      // Update status peminjaman menjadi ditolak
      await _supabase
          .from('peminjaman')
          .update({
            'status': 'ditolak',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id_peminjaman', peminjamanId);

      // Update status semua item menjadi dibatalkan
      await _supabase
          .from('peminjaman_item')
          .update({
            'status': 'dibatalkan',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('peminjaman_id', peminjamanId);

      // Kembalikan status alat ke tersedia
      final items = await _supabase
          .from('peminjaman_item')
          .select('alat_id')
          .eq('peminjaman_id', peminjamanId);

      for (var item in items) {
        await _supabase
            .from('alat')
            .update({
              'status': 'tersedia',
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('id_alat', item['alat_id'])
            .eq('status', 'dipesan');
      }

      // Log aktivitas
      await _logActivity(
        petugasId,
        'REJECT_PEMINJAMAN',
        'peminjaman',
        peminjamanId,
        {
          'action': 'reject',
          'peminjaman_id': peminjamanId,
          'alasan': alasan,
          'items_count': items.length,
        },
      );
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Gagal menolak peminjaman: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> checkAlatAvailability(
    List<String> alatIds,
  ) async {
    try {
      final unavailableAlat = [];

      for (var alatId in alatIds) {
        final alat = await _supabase
            .from('alat')
            .select('kode, nama, status')
            .eq('id_alat', alatId)
            .single();

        if (alat['status'] != 'dipesan') {
          unavailableAlat.add({
            'kode': alat['kode'],
            'nama': alat['nama'],
            'status': alat['status'],
          });
        }
      }

      return {
        'allAvailable': unavailableAlat.isEmpty,
        'unavailableAlat': unavailableAlat,
      };
    } catch (e) {
      return {
        'allAvailable': false,
        'unavailableAlat': [],
        'error': e.toString(),
      };
    }
  }

  Future<void> _setSessionContext(String userId) async {
    try {
      await _supabase.rpc(
        'set_config',
        params: {'config_name': 'app.current_user_id', 'config_value': userId},
      );

      await _supabase.rpc(
        'set_config',
        params: {
          'config_name': 'app.current_user_role',
          'config_value': 'petugas',
        },
      );
    } catch (e) {
      // Tidak fatal
      print('Failed to set session context: $e');
    }
  }

  Future<void> _logActivity(
    String userId,
    String aksi,
    String tabelTarget,
    String barisId,
    Map<String, dynamic> detail,
  ) async {
    try {
      await _supabase.from('log_aktivitas').insert({
        'user_id': userId,
        'aksi': aksi,
        'tabel_target': tabelTarget,
        'baris_id': barisId,
        'detail': detail,
        'waktu': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      // Tidak fatal
      print('Failed to log activity: $e');
    }
  }
}
