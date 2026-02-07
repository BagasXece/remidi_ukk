import 'package:equatable/equatable.dart';
import '../data/models/log_activity_model.dart';
import '../data/models/filter_model.dart';

enum LogStatus {
  initial,
  loading,
  success,
  error,
  loadingMore,
  hasMore,
  noMore,
  filtering,
  exporting,
  exported,
}

class LogState extends Equatable {
  final LogStatus status;
  final List<LogActivity> logs;
  final LogFilter filter;
  final int totalCount;
  final bool hasMore;
  final String? errorMessage;
  final String? successMessage;
  final List<String> availableTables;
  final List<String> availableOperations;
  final List<String> availableUserRoles;
  final Map<String, dynamic>? logStats;
  final bool isLoadingOptions;
  final bool isExporting;

  const LogState({
    this.status = LogStatus.initial,
    this.logs = const [],
    required this.filter,
    this.totalCount = 0,
    this.hasMore = false,
    this.errorMessage,
    this.successMessage,
    this.availableTables = const [],
    this.availableOperations = const [],
    this.availableUserRoles = const [],
    this.logStats,
    this.isLoadingOptions = false,
    this.isExporting = false,
  });

  factory LogState.initial() {
    return LogState(
      status: LogStatus.initial,
      filter: const LogFilter(),
      availableTables: const [],
      availableOperations: const [],
      availableUserRoles: const [],
    );
  }

  factory LogState.loading(LogFilter filter) {
    return LogState(
      status: LogStatus.loading,
      filter: filter,
      availableTables: const [],
      availableOperations: const [],
      availableUserRoles: const [],
    );
  }

  factory LogState.success({
    required List<LogActivity> logs,
    required LogFilter filter,
    required int totalCount,
    required bool hasMore,
    List<String>? availableTables,
    List<String>? availableOperations,
    List<String>? availableUserRoles,
    Map<String, dynamic>? logStats,
  }) {
    return LogState(
      status: LogStatus.success,
      logs: logs,
      filter: filter,
      totalCount: totalCount,
      hasMore: hasMore,
      availableTables: availableTables ?? const [],
      availableOperations: availableOperations ?? const [],
      availableUserRoles: availableUserRoles ?? const [],
      logStats: logStats,
    );
  }

  factory LogState.error(String errorMessage, LogFilter filter) {
    return LogState(
      status: LogStatus.error,
      filter: filter,
      errorMessage: errorMessage,
      availableTables: const [],
      availableOperations: const [],
      availableUserRoles: const [],
    );
  }

  factory LogState.loadingMore(LogState currentState) {
    return currentState.copyWith(
      status: LogStatus.loadingMore,
    );
  }

  int get currentPage => filter.page;
  int get totalPages => (totalCount / filter.limit).ceil();
  bool get isFirstPage => currentPage == 1;
  bool get isLastPage => !hasMore;

  @override
  List<Object?> get props => [
    status,
    logs,
    filter,
    totalCount,
    hasMore,
    errorMessage,
    successMessage,
    availableTables,
    availableOperations,
    availableUserRoles,
    logStats,
    isLoadingOptions,
    isExporting,
  ];

  LogState copyWith({
    LogStatus? status,
    List<LogActivity>? logs,
    LogFilter? filter,
    int? totalCount,
    bool? hasMore,
    String? errorMessage,
    String? successMessage,
    List<String>? availableTables,
    List<String>? availableOperations,
    List<String>? availableUserRoles,
    Map<String, dynamic>? logStats,
    bool? isLoadingOptions,
    bool? isExporting,
  }) {
    return LogState(
      status: status ?? this.status,
      logs: logs ?? this.logs,
      filter: filter ?? this.filter,
      totalCount: totalCount ?? this.totalCount,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: errorMessage ?? this.errorMessage,
      successMessage: successMessage ?? this.successMessage,
      availableTables: availableTables ?? this.availableTables,
      availableOperations: availableOperations ?? this.availableOperations,
      availableUserRoles: availableUserRoles ?? this.availableUserRoles,
      logStats: logStats ?? this.logStats,
      isLoadingOptions: isLoadingOptions ?? this.isLoadingOptions,
      isExporting: isExporting ?? this.isExporting,
    );
  }
}