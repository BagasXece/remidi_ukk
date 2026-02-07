import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../config/supabase_config.dart';
import '../models/log_activity_model.dart';
import '../models/filter_model.dart';

class LogRepository {
  final SupabaseClient _supabase = SupabaseConfig.client;

  Future<LogQueryResult> getLogsWithFilter(LogFilter filter) async {
    try {
      // Build query
      dynamic query = _supabase.from('audit_trail').select('''
            *,
            user_email:app_users(email),
            user_name:app_users(display_name)
          ''');

      // Apply filters
      if (filter.startDate != null) {
        query = query.gte('event_time', filter.startDate!.toIso8601String());
      }
      if (filter.endDate != null) {
        query = query.lte('event_time', filter.endDate!.toIso8601String());
      }
      if (filter.userId != null && filter.userId!.isNotEmpty) {
        query = query.eq('user_id', filter.userId!);
      }
      if (filter.userRole != null && filter.userRole!.isNotEmpty) {
        query = query.eq('user_role', filter.userRole!);
      }
      if (filter.tableName != null && filter.tableName!.isNotEmpty) {
        query = query.eq('table_name', filter.tableName!);
      }
      if (filter.operation != null && filter.operation!.isNotEmpty) {
        query = query.eq('operation', filter.operation!);
      }
      if (filter.searchQuery != null && filter.searchQuery!.isNotEmpty) {
        query = query.or('''
          table_name.ilike.%${filter.searchQuery}%,
          operation.ilike.%${filter.searchQuery}%,
          user_role.ilike.%${filter.searchQuery}%,
          application_name.ilike.%${filter.searchQuery}%
        ''');
      }

      // Apply pagination
      final offset = (filter.page - 1) * filter.limit;
      query = query
          .order('event_time', ascending: false)
          .range(offset, offset + filter.limit - 1);

      // Execute query
      final response = await query;

      // Parse results
      final logs = (response as List)
          .map((json) => LogActivity.fromJson(json))
          .toList();

      return LogQueryResult(
        logs: logs,
        totalCount: logs.length,
        page: filter.page,
        limit: filter.limit,
        hasMore: logs.length == filter.limit,
      );
    } catch (e) {
      throw Exception('Gagal memuat log activity: ${e.toString()}');
    }
  }

  Future<List<String>> getAvailableTables() async {
    try {
      final response = await _supabase
          .from('audit_trail')
          .select('table_name')
          .order('table_name');

      final tables = (response as List)
          .map((item) => item['table_name'] as String)
          .toSet()
          .toList();

      return tables;
    } catch (e) {
      return [
        'alat',
        'peminjaman',
        'app_users',
        'peminjaman_item',
        'pengembalian_item',
      ];
    }
  }

  Future<List<String>> getAvailableOperations() async {
    try {
      final response = await _supabase
          .from('audit_trail')
          .select('operation')
          .order('operation');

      final operations = (response as List)
          .map((item) => item['operation'] as String)
          .toSet()
          .toList();

      return operations;
    } catch (e) {
      return ['INSERT', 'UPDATE', 'DELETE', 'APPROVE', 'REJECT'];
    }
  }

  Future<List<String>> getAvailableUserRoles() async {
    try {
      final response = await _supabase
          .from('audit_trail')
          .select('user_role')
          .order('user_role');

      final roles = (response as List)
          .map((item) => item['user_role'] as String)
          .where((role) => role != null)
          .toSet()
          .toList();

      return roles;
    } catch (e) {
      return ['admin', 'petugas', 'peminjam', 'system'];
    }
  }

  Future<Map<String, dynamic>> getLogStats(
    DateTime? startDate,
    DateTime? endDate,
  ) async {
    try {
      dynamic query = _supabase
          .from('audit_trail')
          .select('operation, table_name');

      if (startDate != null) {
        query = query.gte('event_time', startDate.toIso8601String());
      }
      if (endDate != null) {
        query = query.lte('event_time', endDate.toIso8601String());
      }

      final response = await query;

      final stats = {
        'total_logs': (response as List).length,
        'by_operation': <String, int>{},
        'by_table': <String, int>{},
        'by_hour': <String, int>{},
      };

      // Process response for operation and table stats
      for (final item in response as List) {
        final itemMap = item as Map<String, dynamic>;
        final operation = itemMap['operation'] as String?;
        final table = itemMap['table_name'] as String?;
        // The 'count' field is not selected in the initial query, so we count each item as 1
        final count = 1;

        if (operation != null && operation.isNotEmpty) {
          final byOperation = stats['by_operation'] as Map<String, int>;
          byOperation[operation] = (byOperation[operation] ?? 0) + count;
        }
        if (table != null && table.isNotEmpty) {
          final byTable = stats['by_table'] as Map<String, int>;
          byTable[table] = (byTable[table] ?? 0) + count;
        }
      }

      // Get hourly distribution for last 24 hours
      final hourlyQuery = _supabase
          .from('audit_trail')
          .select('''
            EXTRACT(HOUR FROM event_time) as hour,
            COUNT(*) as count
          ''')
          .gte(
            'event_time',
            DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
          )
          .order('hour');

      final hourlyResponse = await hourlyQuery;

      for (final item in hourlyResponse as List) {
        final itemMap = item as Map<String, dynamic>;
        final hour = itemMap['hour'].toString();
        final count = itemMap['count'] as int;
        (stats['by_hour'] as Map<String, int>)[hour] = count;
      }

      return stats;
    } catch (e) {
      return {
        'total_logs': 0,
        'by_operation': {},
        'by_table': {},
        'by_hour': {},
      };
    }
  }

  Future<Map<String, dynamic>> getLogDetail(String logId) async {
    try {
      final response = await _supabase
          .from('audit_trail')
          .select('''
            *,
            user_email:app_users(email),
            user_name:app_users(display_name)
          ''')
          .eq('id', logId)
          .single();

      final log = LogActivity.fromJson(response as Map<String, dynamic>);

      // Get related records if available
      dynamic relatedData;
      try {
        switch (log.tableName) {
          case 'alat':
            relatedData = await _supabase
                .from('alat')
                .select()
                .eq('id_alat', log.recordId)
                .maybeSingle();
            break;
          case 'peminjaman':
            relatedData = await _supabase
                .from('peminjaman')
                .select()
                .eq('id_peminjaman', log.recordId)
                .maybeSingle();
            break;
          case 'app_users':
            relatedData = await _supabase
                .from('app_users')
                .select()
                .eq('id_user', log.recordId)
                .maybeSingle();
            break;
        }
      } catch (e) {
        // Ignore errors for related data
      }

      return {
        'log': log.toJson(),
        'related_data': relatedData,
        'diff': _calculateDiff(log.oldData, log.newData),
      };
    } catch (e) {
      throw Exception('Gagal memuat detail log: ${e.toString()}');
    }
  }

  Map<String, dynamic> _calculateDiff(
    Map<String, dynamic>? oldData,
    Map<String, dynamic>? newData,
  ) {
    if (oldData == null || newData == null) return {};

    final diff = <String, Map<String, dynamic>>{};

    final allKeys = {...oldData.keys, ...newData.keys};

    for (final key in allKeys) {
      final oldValue = oldData[key];
      final newValue = newData[key];

      if (oldValue != newValue) {
        diff[key] = {'old': oldValue, 'new': newValue, 'changed': true};
      }
    }

    return diff;
  }
}

class LogQueryResult {
  final List<LogActivity> logs;
  final int totalCount;
  final int page;
  final int limit;
  final bool hasMore;

  LogQueryResult({
    required this.logs,
    required this.totalCount,
    required this.page,
    required this.limit,
    required this.hasMore,
  });

  int get totalPages => (totalCount / limit).ceil();
  int get nextPage => hasMore ? page + 1 : page;
  bool get isFirstPage => page == 1;
  bool get isLastPage => !hasMore;
}
