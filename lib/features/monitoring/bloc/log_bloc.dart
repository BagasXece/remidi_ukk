import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repositories/log_repository.dart';
import '../data/models/filter_model.dart';
import 'log_event.dart';
import 'log_state.dart';

class LogBloc extends Bloc<LogEvent, LogState> {
  final LogRepository repository;
  Timer? _searchDebounceTimer;

  LogBloc({required this.repository}) : super(LogState.initial()) {
    on<LoadLogsEvent>(_onLoadLogs);
    on<ApplyFilterEvent>(_onApplyFilter);
    on<SearchLogsEvent>(_onSearchLogs);
    on<LoadMoreLogsEvent>(_onLoadMoreLogs);
    on<ResetFilterEvent>(_onResetFilter);
    on<LoadFilterOptionsEvent>(_onLoadFilterOptions);
    on<LoadLogStatsEvent>(_onLoadLogStats);
    on<ExportLogsEvent>(_onExportLogs);

    // Load initial logs and options
    add(const LoadLogsEvent(filter: LogFilter()));
    add(const LoadFilterOptionsEvent());
  }

  Future<void> _onLoadLogs(LoadLogsEvent event, Emitter<LogState> emit) async {
    if (state.status == LogStatus.loading) return;

    emit(LogState.loading(event.filter));

    try {
      final result = await repository.getLogsWithFilter(event.filter);
      final stats = await repository.getLogStats(
        event.filter.startDate,
        event.filter.endDate,
      );

      emit(
        LogState.success(
          logs: result.logs,
          filter: event.filter,
          totalCount: result.totalCount,
          hasMore: result.hasMore,
          availableTables: state.availableTables,
          availableOperations: state.availableOperations,
          availableUserRoles: state.availableUserRoles,
          logStats: stats,
        ),
      );
    } catch (e) {
      emit(
        LogState.error(
          'Gagal memuat log activity: ${e.toString()}',
          event.filter,
        ),
      );
    }
  }

  Future<void> _onApplyFilter(
    ApplyFilterEvent event,
    Emitter<LogState> emit,
  ) async {
    // Reset to page 1 when applying new filter
    final newFilter = event.filter.copyWith(page: 1);

    emit(state.copyWith(status: LogStatus.filtering, filter: newFilter));

    try {
      final result = await repository.getLogsWithFilter(newFilter);
      final stats = await repository.getLogStats(
        newFilter.startDate,
        newFilter.endDate,
      );

      emit(
        LogState.success(
          logs: result.logs,
          filter: newFilter,
          totalCount: result.totalCount,
          hasMore: result.hasMore,
          availableTables: state.availableTables,
          availableOperations: state.availableOperations,
          availableUserRoles: state.availableUserRoles,
          logStats: stats,
        ),
      );
    } catch (e) {
      emit(
        LogState.error('Gagal menerapkan filter: ${e.toString()}', newFilter),
      );
    }
  }

  Future<void> _onSearchLogs(
    SearchLogsEvent event,
    Emitter<LogState> emit,
  ) async {
    // Debounce search to avoid too many API calls
    _searchDebounceTimer?.cancel();

    _searchDebounceTimer = Timer(const Duration(milliseconds: 500), () async {
      final newFilter = state.filter.copyWith(
        searchQuery: event.query.isEmpty ? null : event.query,
        page: 1,
      );

      add(ApplyFilterEvent(filter: newFilter));
    });
  }

  Future<void> _onLoadMoreLogs(
    LoadMoreLogsEvent event,
    Emitter<LogState> emit,
  ) async {
    if (!state.hasMore || state.status == LogStatus.loadingMore) return;

    emit(state.copyWith(status: LogStatus.loadingMore));

    try {
      final nextPage = state.currentPage + 1;
      final newFilter = state.filter.copyWith(page: nextPage);

      final result = await repository.getLogsWithFilter(newFilter);

      final allLogs = [...state.logs, ...result.logs];

      emit(
        state.copyWith(
          status: LogStatus.success,
          logs: allLogs,
          filter: newFilter,
          totalCount: result.totalCount,
          hasMore: result.hasMore,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: LogStatus.error,
          errorMessage: 'Gagal memuat lebih banyak log: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onResetFilter(
    ResetFilterEvent event,
    Emitter<LogState> emit,
  ) async {
    final resetFilter = const LogFilter();

    emit(state.copyWith(status: LogStatus.loading, filter: resetFilter));

    try {
      final result = await repository.getLogsWithFilter(resetFilter);
      final stats = await repository.getLogStats(null, null);

      emit(
        LogState.success(
          logs: result.logs,
          filter: resetFilter,
          totalCount: result.totalCount,
          hasMore: result.hasMore,
          availableTables: state.availableTables,
          availableOperations: state.availableOperations,
          availableUserRoles: state.availableUserRoles,
          logStats: stats,
        ),
      );
    } catch (e) {
      emit(LogState.error('Gagal reset filter: ${e.toString()}', resetFilter));
    }
  }

  Future<void> _onLoadFilterOptions(
    LoadFilterOptionsEvent event,
    Emitter<LogState> emit,
  ) async {
    emit(state.copyWith(isLoadingOptions: true));

    try {
      final tables = await repository.getAvailableTables();
      final operations = await repository.getAvailableOperations();
      final roles = await repository.getAvailableUserRoles();

      emit(
        state.copyWith(
          availableTables: tables,
          availableOperations: operations,
          availableUserRoles: roles,
          isLoadingOptions: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingOptions: false,
          errorMessage: 'Gagal memuat opsi filter: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onLoadLogStats(
    LoadLogStatsEvent event,
    Emitter<LogState> emit,
  ) async {
    try {
      final stats = await repository.getLogStats(
        event.startDate,
        event.endDate,
      );

      emit(state.copyWith(logStats: stats));
    } catch (e) {
      print('Failed to load log stats: $e');
    }
  }

  Future<void> _onExportLogs(
    ExportLogsEvent event,
    Emitter<LogState> emit,
  ) async {
    emit(state.copyWith(isExporting: true));

    try {
      // Simulate export process
      await Future.delayed(const Duration(seconds: 2));

      // Get all logs for export (without pagination)
      final exportFilter = event.filter.copyWith(limit: 1000, page: 1);
      final result = await repository.getLogsWithFilter(exportFilter);

      // In real implementation, you would:
      // 1. Generate CSV/PDF file
      // 2. Save to device or download
      // 3. Return file path/URL

      emit(
        state.copyWith(
          isExporting: false,
          successMessage:
              '${result.logs.length} log berhasil diekspor ke ${event.format}',
        ),
      );

      // Clear success message after 3 seconds
      await Future.delayed(const Duration(seconds: 3));
      emit(state.copyWith(successMessage: null));
    } catch (e) {
      emit(
        state.copyWith(
          isExporting: false,
          errorMessage: 'Gagal mengekspor log: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _searchDebounceTimer?.cancel();
    return super.close();
  }
}
