import 'package:peminjaman_alat_app/config/supabase_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/pengembalian_model.dart';
import '../models/denda_model.dart';

class PengembalianRepository {
  final SupabaseClient _supabase = SupabaseConfig.client;

  Future<List<PeminjamanAktif>> getPeminjamanAktif() async {
    try {
      // Query untuk mengambil peminjaman aktif dengan status 'disetujui'
      final response = await _supabase
          .from('v_peminjaman_aktif_detail')
          .select()
          .eq('status_peminjaman', 'disetujui')
          .order('tanggal_pengajuan', ascending: false);

      if (response.isEmpty) return [];

      final List<PeminjamanAktif> result = [];

      for (var peminjaman in response) {
        // Ambil items yang masih dipinjam untuk peminjaman ini
        final itemsResponse = await _supabase
            .from('v_keterlambatan_detail')
            .select()
            .eq('peminjaman_id', peminjaman['id_peminjaman']);

        // Filter hanya item dengan status dipinjam
        final items = itemsResponse
            .where((item) => item['status'] == 'dipinjam')
            .map((item) => PeminjamanItemAktif.fromJson(item))
            .toList();

        if (items.isNotEmpty) {
          final peminjamanAktif = PeminjamanAktif(
            id: peminjaman['id_peminjaman'],
            kodePeminjaman: peminjaman['kode_peminjaman'],
            peminjamId: peminjaman['peminjam_id'],
            peminjamNama: peminjaman['nama_peminjam'],
            peminjamEmail: peminjaman['email_peminjam'],
            createdAt: DateTime.parse(peminjaman['tanggal_pengajuan']),
            disetujuiPada: peminjaman['tanggal_disetujui'] != null
                ? DateTime.parse(peminjaman['tanggal_disetujui'])
                : null,
            items: items,
          );

          result.add(peminjamanAktif);
        }
      }

      return result;
    } catch (e) {
      throw Exception('Gagal memuat peminjaman aktif: ${e.toString()}');
    }
  }

  Future<DendaDetail> hitungDenda({
    required String peminjamanItemId,
    required String kondisiKembali,
    required DateTime waktuKembali,
  }) async {
    try {
      // Panggil fungsi database fn_calculate_denda_final
      final result = await _supabase.rpc(
        'fn_calculate_denda_final',
        params: {
          'p_item_id': peminjamanItemId,
          'p_kondisi_kembali': kondisiKembali,
          'p_waktu_kembali': waktuKembali.toIso8601String(),
        },
      );

      // Ambil detail tambahan untuk ditampilkan
      final itemDetail = await _supabase
          .from('v_keterlambatan_detail')
          .select()
          .eq('id_peminjaman_item', peminjamanItemId)
          .single();

      final config = await _supabase
          .from('sistem_konfigurasi')
          .select('nilai_int')
          .eq('kunci', 'max_denda_cap_persen')
          .single();

      // Hitung detail denda (simulasi untuk ditampilkan di UI)
      final dendaTerlambat = _hitungDendaTerlambat(
        DateTime.parse(itemDetail['jatuh_tempo']),
        waktuKembali,
        itemDetail['tarif_per_hari'],
      );

      final dendaKondisi = await _hitungDendaKondisi(
        itemDetail['harga_perkiraan'],
        kondisiKembali,
      );

      return DendaDetail(
        peminjamanItemId: peminjamanItemId,
        terlambatHari: itemDetail['hari_terlambat'] ?? 0,
        tarifPerHari: itemDetail['tarif_per_hari'],
        dendaTerlambat: dendaTerlambat,
        dendaKondisi: dendaKondisi,
        totalDenda: result,
        hargaAlat: itemDetail['harga_perkiraan'],
        maxDendaCap: config['nilai_int'] ?? 150,
        jatuhTempo: DateTime.parse(itemDetail['jatuh_tempo']),
        waktuKembali: waktuKembali,
        kondisiKembali: kondisiKembali,
      );
    } on PostgrestException catch (e) {
      if (e.message.contains('ITEM_TIDAK_SEDANG_DIPINJAM')) {
        throw Exception('Item tidak sedang dipinjam');
      }
      throw Exception('Gagal menghitung denda: ${e.message}');
    } catch (e) {
      throw Exception('Gagal menghitung denda: ${e.toString()}');
    }
  }

  int _hitungDendaTerlambat(
    DateTime jatuhTempo,
    DateTime waktuKembali,
    int tarifPerHari,
  ) {
    if (waktuKembali.isBefore(jatuhTempo) ||
        waktuKembali.isAtSameMomentAs(jatuhTempo)) {
      return 0;
    }

    final terlambatHari = waktuKembali.difference(jatuhTempo).inDays;

    // Ambil konfigurasi tier dari database (simplified)
    const tier1 = 3;
    const tier2 = 7;
    const tier3Multiplier = 3;

    if (terlambatHari <= tier1) {
      return terlambatHari * tarifPerHari;
    } else if (terlambatHari <= tier2) {
      return (tier1 * tarifPerHari) +
          ((terlambatHari - tier1) * tarifPerHari * 2);
    } else {
      return (tier1 * tarifPerHari) +
          ((tier2 - tier1) * tarifPerHari * 2) +
          ((terlambatHari - tier2) * tarifPerHari * tier3Multiplier);
    }
  }

  Future<int> _hitungDendaKondisi(int hargaAlat, String kondisiKembali) async {
    // Ambil konfigurasi dari database
    final config = await _supabase
        .from('sistem_konfigurasi')
        .select('nilai_int, kunci')
        .inFilter('kunci', ['denda_kerusakan_persen', 'denda_hilang_persen'])
        .then((results) {
          final map = <String, int>{};
          for (var row in results) {
            map[row['kunci']] = row['nilai_int'];
          }
          return map;
        });

    switch (kondisiKembali) {
      case 'rusak':
        final persen = config['denda_kerusakan_persen'] ?? 30;
        return (hargaAlat * persen) ~/ 100;
      case 'hilang':
        final persen = config['denda_hilang_persen'] ?? 100;
        return (hargaAlat * persen) ~/ 100;
      default:
        return 0;
    }
  }

  Future<PengembalianResult> prosesPengembalian({
    required String peminjamanItemId,
    required String kondisiKembali,
    required String petugasId,
    required String catatan,
  }) async {
    try {
      // Validasi: item harus dalam status dipinjam
      final item = await _supabase
          .from('peminjaman_item')
          .select('status, alat_id, alat:nama')
          .eq('id_peminjaman_item', peminjamanItemId)
          .single();

      if (item['status'] != 'dipinjam') {
        return PengembalianResult.error(
          peminjamanItemId: peminjamanItemId,
          error: 'Item tidak sedang dipinjam atau sudah dikembalikan',
        );
      }

      // Set session context untuk trigger
      await _setSessionContext(petugasId);

      // Panggil stored procedure untuk proses pengembalian
      final result = await _supabase.rpc(
        'sp_proses_pengembalian_fixed',
        params: {
          'p_item_id': peminjamanItemId,
          'p_kondisi_kembali': kondisiKembali,
          'p_petugas_id': petugasId,
          'p_catatan': catatan,
        },
      );

      final status = result['p_status'];
      final message = result['p_message'];
      final totalDenda = result['p_total_denda'] ?? 0;

      if (status != 'success') {
        return PengembalianResult.error(
          peminjamanItemId: peminjamanItemId,
          error: message,
        );
      }

      // Ambil nama alat untuk response
      final alat = await _supabase
          .from('alat')
          .select('nama')
          .eq('id_alat', item['alat_id'])
          .single();

      return PengembalianResult.success(
        peminjamanItemId: peminjamanItemId,
        alatId: item['alat_id'],
        alatNama: alat['nama'],
        waktuKembali: DateTime.now(),
        kondisiKembali: kondisiKembali,
        totalDenda: totalDenda,
        message: message,
      );
    } on PostgrestException catch (e) {
      return PengembalianResult.error(
        peminjamanItemId: peminjamanItemId,
        error: 'Database error: ${e.message}',
      );
    } catch (e) {
      return PengembalianResult.error(
        peminjamanItemId: peminjamanItemId,
        error: 'Gagal memproses pengembalian: ${e.toString()}',
      );
    }
  }

  Future<void> updateStatusPeminjaman(String peminjamanId) async {
    try {
      // Cek apakah semua item dalam peminjaman sudah dikembalikan
      final items = await _supabase
          .from('peminjaman_item')
          .select('status')
          .eq('peminjaman_id', peminjamanId);

      final semuaDikembalikan = items.every(
        (item) =>
            item['status'] == 'dikembalikan' || item['status'] == 'dibatalkan',
      );

      if (semuaDikembalikan) {
        await _supabase
            .from('peminjaman')
            .update({
              'status': 'selesai',
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('id_peminjaman', peminjamanId);
      }
    } catch (e) {
      print('Gagal update status peminjaman: $e');
    }
  }

  Future<Map<String, dynamic>> getPengembalianStats() async {
    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);

      final totalPengembalian = await _supabase
          .from('pengembalian_item')
          .count(CountOption.exact)
          .gte('created_at', startOfDay.toIso8601String());

      final totalDendaHariIni = await _supabase
          .from('pengembalian_item')
          .select('total_denda')
          .gte('created_at', startOfDay.toIso8601String())
          .then((results) {
            return results.fold<int>(
              0,
              (sum, item) => sum + ((item['total_denda'] ?? 0) as int),
            );
          });

      final terlambatCount = await _supabase
          .from('pengembalian_item')
          .count(CountOption.exact)
          .gte('created_at', startOfDay.toIso8601String())
          .gt('terlambat_hari', 0);

      final rusakCount = await _supabase
          .from('pengembalian_item')
          .count(CountOption.exact)
          .gte('created_at', startOfDay.toIso8601String())
          .eq('kondisi_kembali', 'rusak');

      final hilangCount = await _supabase
          .from('pengembalian_item')
          .count(CountOption.exact)
          .gte('created_at', startOfDay.toIso8601String())
          .eq('kondisi_kembali', 'hilang');

      return {
        'total_pengembalian': totalPengembalian,
        'total_denda': totalDendaHariIni,
        'terlambat_count': terlambatCount,
        'rusak_count': rusakCount,
        'hilang_count': hilangCount,
      };
    } catch (e) {
      return {
        'total_pengembalian': 0,
        'total_denda': 0,
        'terlambat_count': 0,
        'rusak_count': 0,
        'hilang_count': 0,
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
      print('Failed to set session context: $e');
    }
  }

  Future<void> logAktivitas(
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
      print('Failed to log activity: $e');
    }
  }
}
