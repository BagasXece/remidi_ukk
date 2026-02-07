import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../config/supabase_config.dart';
import '../models/system_status_model.dart';

class MonitoringRepository {
  final SupabaseClient _supabase = SupabaseConfig.client;

  Future<SystemStatus> getSystemStatus() async {
    try {
      final response = await _supabase
          .from('v_dashboard_operasional')
          .select()
          .single()
          .timeout(const Duration(seconds: 10));

      return SystemStatus.fromJson(response);
    } catch (e) {
      throw Exception('Gagal memuat status sistem: ${e.toString()}');
    }
  }

  Future<List<Map<String, dynamic>>> getRealTimeAlatStatus() async {
    try {
      final response = await _supabase
          .from('alat')
          .select('status, kondisi, count(*)')
          .filter('deleted_at', 'is', null);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Gagal memuat status alat real-time: ${e.toString()}');
    }
  }

  Future<List<Map<String, dynamic>>> getActiveDelinquencies() async {
    try {
      // Menggunakan view v_keterlambatan_detail
      final response = await _supabase
          .from('v_keterlambatan_detail')
          .select()
          .limit(10);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Gagal memuat data keterlambatan: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> getSystemHealthCheck() async {
    try {
      // Execute stored function untuk health check
      final response = await _supabase.rpc('fc_system_health_check').select();

      final checks = List<Map<String, dynamic>>.from(response);

      int criticalCount = 0;
      int warningCount = 0;
      int healthyCount = 0;

      for (final check in checks) {
        final severity = check['severity'] as String;
        if (severity == 'CRITICAL')
          criticalCount++;
        else if (severity == 'HIGH')
          criticalCount++;
        else if (severity == 'MEDIUM')
          warningCount++;
        else
          healthyCount++;
      }

      return {
        'checks': checks,
        'critical_count': criticalCount,
        'warning_count': warningCount,
        'healthy_count': healthyCount,
        'total_checks': checks.length,
        'health_percentage': ((healthyCount / checks.length) * 100).toInt(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      throw Exception('Gagal melakukan health check: ${e.toString()}');
    }
  }

  Future<List<Map<String, dynamic>>> getRecentHighValueActivities() async {
    try {
      // Query untuk aktivitas penting dalam 24 jam terakhir
      final response = await _supabase
          .from('audit_trail')
          .select()
          .gte(
            'event_time',
            DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
          )
          .filter('operation', 'in', [
            'INSERT',
            'UPDATE',
            'DELETE',
            'APPROVE',
            'REJECT',
          ])
          .order('event_time', ascending: false)
          .limit(20);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Gagal memuat aktivitas penting: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> getSystemMetricsTrend() async {
    try {
      // Get metrics for last 7 days
      final now = DateTime.now();
      final sevenDaysAgo = now.subtract(const Duration(days: 7));

      // Peminjaman per hari
      final peminjamanResponse = await _supabase
          .from('peminjaman')
          .select('created_at')
          .gte('created_at', sevenDaysAgo.toIso8601String())
          .order('created_at');

      // Pengembalian per hari
      final pengembalianResponse = await _supabase
          .from('pengembalian_item')
          .select('created_at, total_denda')
          .gte('created_at', sevenDaysAgo.toIso8601String())
          .order('created_at');

      // Group by date
      final peminjamanByDate = _groupByDate(peminjamanResponse, 'created_at');
      final pengembalianByDate = _groupByDate(
        pengembalianResponse,
        'created_at',
      );
      final dendaByDate = _sumByDate(
        pengembalianResponse,
        'created_at',
        'total_denda',
      );

      return {
        'peminjaman_trend': peminjamanByDate,
        'pengembalian_trend': pengembalianByDate,
        'denda_trend': dendaByDate,
        'start_date': sevenDaysAgo.toIso8601String(),
        'end_date': now.toIso8601String(),
      };
    } catch (e) {
      throw Exception('Gagal memuat trend metrics: ${e.toString()}');
    }
  }

  Map<String, int> _groupByDate(List<dynamic> data, String dateField) {
    final result = <String, int>{};

    for (final item in data) {
      final date = DateTime.parse(
        item[dateField],
      ).toIso8601String().split('T')[0];
      result[date] = (result[date] ?? 0) + 1;
    }

    return result;
  }

  Map<String, int> _sumByDate(
    List<dynamic> data,
    String dateField,
    String valueField,
  ) {
    final result = <String, int>{};

    for (final item in data) {
      final date = DateTime.parse(
        item[dateField],
      ).toIso8601String().split('T')[0];
      final value = (item[valueField] ?? 0) as num;
      result[date] = (result[date] ?? 0) + value.toInt();
    }

    return result;
  }
}
