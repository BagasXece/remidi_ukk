import 'package:equatable/equatable.dart';

class LogFilter extends Equatable {
  final DateTime? startDate;
  final DateTime? endDate;
  final String? userId;
  final String? userRole;
  final String? tableName;
  final String? operation;
  final String? searchQuery;
  final int page;
  final int limit;

  const LogFilter({
    this.startDate,
    this.endDate,
    this.userId,
    this.userRole,
    this.tableName,
    this.operation,
    this.searchQuery,
    this.page = 1,
    this.limit = 20,
  });

  LogFilter copyWith({
    DateTime? startDate,
    DateTime? endDate,
    String? userId,
    String? userRole,
    String? tableName,
    String? operation,
    String? searchQuery,
    int? page,
    int? limit,
  }) {
    return LogFilter(
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      userId: userId ?? this.userId,
      userRole: userRole ?? this.userRole,
      tableName: tableName ?? this.tableName,
      operation: operation ?? this.operation,
      searchQuery: searchQuery ?? this.searchQuery,
      page: page ?? this.page,
      limit: limit ?? this.limit,
    );
  }

  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{};
    
    if (startDate != null) {
      params['start_date'] = startDate!.toIso8601String();
    }
    if (endDate != null) {
      params['end_date'] = endDate!.toIso8601String();
    }
    if (userId != null && userId!.isNotEmpty) {
      params['user_id'] = userId;
    }
    if (userRole != null && userRole!.isNotEmpty) {
      params['user_role'] = userRole;
    }
    if (tableName != null && tableName!.isNotEmpty) {
      params['table_name'] = tableName;
    }
    if (operation != null && operation!.isNotEmpty) {
      params['operation'] = operation;
    }
    if (searchQuery != null && searchQuery!.isNotEmpty) {
      params['search'] = searchQuery;
    }
    
    params['page'] = page;
    params['limit'] = limit;
    params['offset'] = (page - 1) * limit;
    
    return params;
  }

  bool get hasFilters {
    return startDate != null ||
        endDate != null ||
        (userId != null && userId!.isNotEmpty) ||
        (userRole != null && userRole!.isNotEmpty) ||
        (tableName != null && tableName!.isNotEmpty) ||
        (operation != null && operation!.isNotEmpty) ||
        (searchQuery != null && searchQuery!.isNotEmpty);
  }

  @override
  List<Object?> get props => [
    startDate,
    endDate,
    userId,
    userRole,
    tableName,
    operation,
    searchQuery,
    page,
    limit,
  ];
}