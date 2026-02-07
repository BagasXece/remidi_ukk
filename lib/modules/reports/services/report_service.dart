import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../config/supabase_config.dart';
import '../models/report_filter.dart';
import '../models/report_summary.dart';
import '../models/report_data.dart';

class ReportService {
  final SupabaseClient _supabase = SupabaseConfig.client;
  final String _currentUserId;
  final String _currentUserRole;

  ReportService({
    required String currentUserId,
    required String currentUserRole,
  }) : _currentUserId = currentUserId,
       _currentUserRole = currentUserRole;

  // Helper method untuk menambahkan filter berdasarkan role
  PostgrestFilterBuilder<dynamic> _applyRoleFilter(
    PostgrestFilterBuilder<dynamic> query,
  ) {
    if (_currentUserRole == 'petugas') {
      return query.eq('disetujui_oleh', _currentUserId);
    }
    return query;
  }

  // Helper method untuk format tanggal
  String _formatDate(DateTime date) {
    return date.toIso8601String();
  }

  // 1. LAPORAN PEMINJAMAN
  Future<List<ReportData>> getLoanReport(ReportFilter filter) async {
    try {
      PostgrestFilterBuilder<dynamic> query = _supabase
          .from('v_peminjaman_aktif_detail')
          .select()
          .gte('tanggal_pengajuan', _formatDate(filter.startDate))
          .lte('tanggal_pengajuan', _formatDate(filter.endDate));

      // Filter berdasarkan role
      query = _applyRoleFilter(query);

      // Filter tambahan untuk admin
      if (_currentUserRole == 'admin') {
        if (filter.petugasId != null) {
          query = query.eq('disetujui_oleh', filter.petugasId!);
        }
        if (filter.statuses != null && filter.statuses!.isNotEmpty) {
          query = query.filter('status_peminjaman', 'in', filter.statuses!);
        }
      } else {
        // Untuk petugas, hanya status tertentu
        query = query.filter('status_peminjaman', 'in', [
          'menunggu',
          'disetujui',
          'selesai',
        ]);
      }

      final data = await query;

      return data.map<ReportData>((item) {
        return ReportData.fromJson(item, ReportType.loan);
      }).toList();
    } catch (e) {
      throw Exception('Gagal mengambil laporan peminjaman: $e');
    }
  }

  // 2. LAPORAN PENGEMBALIAN
  Future<List<ReportData>> getReturnReport(ReportFilter filter) async {
    try {
      PostgrestFilterBuilder<dynamic> query = _supabase
          .from('v_keterlambatan_detail')
          .select()
          .gte('tanggal_disetujui', _formatDate(filter.startDate))
          .lte('tanggal_disetujui', _formatDate(filter.endDate));

      // Filter berdasarkan role
      query = _applyRoleFilter(query);

      if (_currentUserRole == 'admin' && filter.petugasId != null) {
        query = query.eq('disetujui_oleh_nama', filter.petugasId!);
      }

      final data = await query;

      return data.map<ReportData>((item) {
        return ReportData.fromJson(item, ReportType.return_);
      }).toList();
    } catch (e) {
      throw Exception('Gagal mengambil laporan pengembalian: $e');
    }
  }

  // 3. LAPORAN DENDA
  Future<List<ReportData>> getFineReport(ReportFilter filter) async {
    try {
      // Gunakan function database untuk menghitung denda per periode
      final response = await _supabase.rpc(
        'get_denda_per_periode',
        params: {
          'start_date': _formatDate(filter.startDate),
          'end_date': _formatDate(filter.endDate),
          'petugas_id': _currentUserRole == 'admin'
              ? filter.petugasId
              : _currentUserId,
          'role': _currentUserRole,
        },
      );

      final List<dynamic> data = response as List<dynamic>;

      return data.map<ReportData>((item) {
        return ReportData.fromJson(
          item as Map<String, dynamic>,
          ReportType.fine,
        );
      }).toList();
    } catch (e) {
      // Fallback ke query langsung jika function tidak ada
      var query = _supabase
          .from('pengembalian_item')
          .select('''
            *,
            peminjaman_item:peminjaman_item_id (
              peminjaman:peminjaman_id (
                kode_peminjaman,
                peminjam:app_users!peminjam_id (
                  display_name,
                  email
                )
              )
            )
          ''')
          .gte('created_at', _formatDate(filter.startDate))
          .lte('created_at', _formatDate(filter.endDate))
          .gt('total_denda', 0);

      if (_currentUserRole == 'petugas') {
        query = query.eq(
          'peminjaman_item.peminjaman.disetujui_oleh',
          _currentUserId,
        );
      }

      final data = await query;

      return data.map<ReportData>((item) {
        return ReportData.fromJson(item, ReportType.fine);
      }).toList();
    }
  }

  // 4. LAPORAN AKTIVITAS
  Future<List<ReportData>> getActivityReport(ReportFilter filter) async {
    try {
      PostgrestFilterBuilder<dynamic> query = _supabase
          .from('log_aktivitas')
          .select('''
            *,
            user:app_users!user_id (
              display_name,
              email,
              role
            )
          ''')
          .gte('waktu', _formatDate(filter.startDate))
          .lte('waktu', _formatDate(filter.endDate));

      // Filter berdasarkan role
      if (_currentUserRole == 'petugas') {
        query = query.eq('user_id', _currentUserId);
      } else if (_currentUserRole == 'admin' && filter.petugasId != null) {
        query = query.eq('user_id', filter.petugasId!);
      }

      // Filter aksi untuk petugas
      if (_currentUserRole == 'petugas') {
        query = query.filter('aksi', 'in', [
          'APPROVE_PEMINJAMAN',
          'PENGEMBALIAN_ALAT',
          'REJECT_PEMINJAMAN',
        ]);
      }

      final data = await query;

      return data.map<ReportData>((item) {
        return ReportData.fromJson(item, ReportType.activity);
      }).toList();
    } catch (e) {
      throw Exception('Gagal mengambil laporan aktivitas: $e');
    }
  }

  // 5. RINGKASAN STATISTIK
  Future<ReportSummary> getSummary(ReportFilter filter) async {
    try {
      // Panggil function database untuk ringkasan
      final response = await _supabase.rpc(
        'get_report_summary',
        params: {
          'start_date': _formatDate(filter.startDate),
          'end_date': _formatDate(filter.endDate),
          'petugas_id': _currentUserRole == 'admin'
              ? filter.petugasId
              : _currentUserId,
          'role': _currentUserRole,
        },
      );

      return ReportSummary.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      // Fallback ke query manual
      final loanData = await getLoanReport(filter);
      final returnData = await getReturnReport(filter);
      final fineData = await getFineReport(filter);

      final totalLoans = loanData.length;
      final completedLoans = loanData
          .where((item) => item.status == 'selesai')
          .length;
      final pendingLoans = loanData
          .where((item) => item.status == 'menunggu')
          .length;
      final approvedLoans = loanData
          .where((item) => item.status == 'disetujui')
          .length;
      final rejectedLoans = loanData
          .where((item) => item.status == 'ditolak')
          .length;
      final lateReturns = returnData
          .where((item) => (item.daysLate ?? 0) > 0)
          .length;
      final totalFines = fineData.fold(0.0, (sum, item) => sum + item.amount);
      final activeLoans = loanData
          .where((item) => item.status == 'disetujui')
          .length;

      return ReportSummary(
        total: totalLoans,
        completed: completedLoans,
        pending: pendingLoans,
        approved: approvedLoans,
        rejected: rejectedLoans,
        lateReturns: lateReturns,
        totalFines: totalFines,
        activeLoans: activeLoans,
      );
    }
  }

  // 6. EXPORT DATA
  Future<String> exportReport(ReportFilter filter, String format) async {
    try {
      // Panggil Edge Function untuk export
      final response = await _supabase.functions.invoke(
        'export-report',
        body: {
          'filter': filter.toJson(),
          'format': format,
          'user_id': _currentUserId,
          'user_role': _currentUserRole,
        },
      );

      return response.data['download_url'];
    } catch (e) {
      throw Exception('Gagal export laporan: $e');
    }
  }
}
