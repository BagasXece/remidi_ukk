import 'package:equatable/equatable.dart';
import '../data/models/system_status_model.dart';

enum MonitoringStatus {
  initial,
  loading,
  success,
  error,
  refreshing,
  exporting,
  exported,
}

class MonitoringState extends Equatable {
  final MonitoringStatus status;
  final SystemStatus? systemStatus;
  final Map<String, dynamic>? healthCheck;
  final Map<String, dynamic>? realTimeMetrics;
  final Map<String, dynamic>? metricsTrend;
  final String? errorMessage;
  final String? successMessage;
  final bool isAutoRefresh;
  final DateTime? lastUpdate;

  const MonitoringState({
    this.status = MonitoringStatus.initial,
    this.systemStatus,
    this.healthCheck,
    this.realTimeMetrics,
    this.metricsTrend,
    this.errorMessage,
    this.successMessage,
    this.isAutoRefresh = false,
    this.lastUpdate,
  });

  factory MonitoringState.initial() {
    return const MonitoringState(status: MonitoringStatus.initial);
  }

  factory MonitoringState.loading({bool refreshing = false}) {
    return MonitoringState(
      status: refreshing
          ? MonitoringStatus.refreshing
          : MonitoringStatus.loading,
      lastUpdate: DateTime.now(),
    );
  }

  factory MonitoringState.success({
    required SystemStatus systemStatus,
    Map<String, dynamic>? healthCheck,
    Map<String, dynamic>? realTimeMetrics,
    Map<String, dynamic>? metricsTrend,
  }) {
    return MonitoringState(
      status: MonitoringStatus.success,
      systemStatus: systemStatus,
      healthCheck: healthCheck,
      realTimeMetrics: realTimeMetrics,
      metricsTrend: metricsTrend,
      lastUpdate: DateTime.now(),
    );
  }

  factory MonitoringState.error(String errorMessage) {
    return MonitoringState(
      status: MonitoringStatus.error,
      errorMessage: errorMessage,
      lastUpdate: DateTime.now(),
    );
  }

  factory MonitoringState.exporting() {
    return const MonitoringState(status: MonitoringStatus.exporting);
  }

  factory MonitoringState.exported(String successMessage) {
    return MonitoringState(
      status: MonitoringStatus.exported,
      successMessage: successMessage,
      lastUpdate: DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    status,
    systemStatus,
    healthCheck,
    realTimeMetrics,
    metricsTrend,
    errorMessage,
    successMessage,
    isAutoRefresh,
    lastUpdate,
  ];

  MonitoringState copyWith({
    MonitoringStatus? status,
    SystemStatus? systemStatus,
    Map<String, dynamic>? healthCheck,
    Map<String, dynamic>? realTimeMetrics,
    Map<String, dynamic>? metricsTrend,
    String? errorMessage,
    String? successMessage,
    bool? isAutoRefresh,
    DateTime? lastUpdate,
  }) {
    return MonitoringState(
      status: status ?? this.status,
      systemStatus: systemStatus ?? this.systemStatus,
      healthCheck: healthCheck ?? this.healthCheck,
      realTimeMetrics: realTimeMetrics ?? this.realTimeMetrics,
      metricsTrend: metricsTrend ?? this.metricsTrend,
      errorMessage: errorMessage ?? this.errorMessage,
      successMessage: successMessage ?? this.successMessage,
      isAutoRefresh: isAutoRefresh ?? this.isAutoRefresh,
      lastUpdate: lastUpdate ?? this.lastUpdate,
    );
  }
}
