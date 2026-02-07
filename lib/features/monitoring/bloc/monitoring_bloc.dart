import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repositories/monitoring_repository.dart';
import 'monitoring_event.dart';
import 'monitoring_state.dart';

class MonitoringBloc extends Bloc<MonitoringEvent, MonitoringState> {
  final MonitoringRepository repository;
  Timer? _autoRefreshTimer;
  StreamSubscription? _realTimeSubscription;

  MonitoringBloc({required this.repository})
      : super(MonitoringState.initial()) {
    
    on<LoadSystemStatusEvent>(_onLoadSystemStatus);
    on<LoadSystemHealthCheckEvent>(_onLoadSystemHealthCheck);
    on<LoadRealTimeMetricsEvent>(_onLoadRealTimeMetrics);
    on<LoadMetricsTrendEvent>(_onLoadMetricsTrend);
    on<RefreshMonitoringDataEvent>(_onRefreshMonitoringData);
    on<ExportMonitoringReportEvent>(_onExportMonitoringReport);

    // Load initial data
    add(const LoadSystemStatusEvent());
    add(const LoadSystemHealthCheckEvent());
  }

  Future<void> _onLoadSystemStatus(
    LoadSystemStatusEvent event,
    Emitter<MonitoringState> emit,
  ) async {
    if (state.status == MonitoringStatus.loading) return;

    emit(state.copyWith(
      status: MonitoringStatus.loading,
      isAutoRefresh: false,
    ));

    try {
      final systemStatus = await repository.getSystemStatus();
      emit(state.copyWith(
        status: MonitoringStatus.success,
        systemStatus: systemStatus,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MonitoringStatus.error,
        errorMessage: 'Gagal memuat status sistem: ${e.toString()}',
      ));
    }
  }

  Future<void> _onLoadSystemHealthCheck(
    LoadSystemHealthCheckEvent event,
    Emitter<MonitoringState> emit,
  ) async {
    try {
      final healthCheck = await repository.getSystemHealthCheck();
      emit(state.copyWith(healthCheck: healthCheck));
    } catch (e) {
      // Don't emit error for health check, just log
      print('Health check failed: $e');
    }
  }

  Future<void> _onLoadRealTimeMetrics(
    LoadRealTimeMetricsEvent event,
    Emitter<MonitoringState> emit,
  ) async {
    try {
      final alatStatus = await repository.getRealTimeAlatStatus();
      final delinquencies = await repository.getActiveDelinquencies();
      final recentActivities = await repository.getRecentHighValueActivities();

      emit(state.copyWith(
        realTimeMetrics: {
          'alat_status': alatStatus,
          'delinquencies': delinquencies,
          'recent_activities': recentActivities,
          'last_updated': DateTime.now().toIso8601String(),
        },
      ));
    } catch (e) {
      print('Real-time metrics failed: $e');
    }
  }

  Future<void> _onLoadMetricsTrend(
    LoadMetricsTrendEvent event,
    Emitter<MonitoringState> emit,
  ) async {
    try {
      final metricsTrend = await repository.getSystemMetricsTrend();
      emit(state.copyWith(metricsTrend: metricsTrend));
    } catch (e) {
      print('Metrics trend failed: $e');
    }
  }

  Future<void> _onRefreshMonitoringData(
    RefreshMonitoringDataEvent event,
    Emitter<MonitoringState> emit,
  ) async {
    emit(state.copyWith(
      status: MonitoringStatus.refreshing,
      isAutoRefresh: true,
    ));

    try {
      final systemStatus = await repository.getSystemStatus();
      final healthCheck = await repository.getSystemHealthCheck();
      final realTimeMetrics = {
        'alat_status': await repository.getRealTimeAlatStatus(),
        'delinquencies': await repository.getActiveDelinquencies(),
        'recent_activities': await repository.getRecentHighValueActivities(),
        'last_updated': DateTime.now().toIso8601String(),
      };

      emit(state.copyWith(
        status: MonitoringStatus.success,
        systemStatus: systemStatus,
        healthCheck: healthCheck,
        realTimeMetrics: realTimeMetrics,
        lastUpdate: DateTime.now(),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MonitoringStatus.error,
        errorMessage: 'Gagal refresh data: ${e.toString()}',
        lastUpdate: DateTime.now(),
      ));
    }
  }

  Future<void> _onExportMonitoringReport(
    ExportMonitoringReportEvent event,
    Emitter<MonitoringState> emit,
  ) async {
    emit(state.copyWith(status: MonitoringStatus.exporting));

    try {
      // Simulate export process
      await Future.delayed(const Duration(seconds: 2));

      emit(state.copyWith(
        status: MonitoringStatus.exported,
        successMessage: 'Laporan berhasil diekspor dalam format ${event.format.toUpperCase()}',
      ));

      // Reset status after 3 seconds
      await Future.delayed(const Duration(seconds: 3));
      emit(state.copyWith(
        status: MonitoringStatus.success,
        successMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MonitoringStatus.error,
        errorMessage: 'Gagal mengekspor laporan: ${e.toString()}',
      ));
    }
  }

  void startAutoRefresh({Duration interval = const Duration(minutes: 5)}) {
    _stopAutoRefresh();
    
    _autoRefreshTimer = Timer.periodic(interval, (_) {
      add(const RefreshMonitoringDataEvent());
    });
  }

  void stopAutoRefresh() {
    _stopAutoRefresh();
  }

  void _stopAutoRefresh() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = null;
    _realTimeSubscription?.cancel();
    _realTimeSubscription = null;
  }

  @override
  Future<void> close() {
    _stopAutoRefresh();
    return super.close();
  }
}