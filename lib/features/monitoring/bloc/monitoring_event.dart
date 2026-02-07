import 'package:equatable/equatable.dart';

abstract class MonitoringEvent extends Equatable {
  const MonitoringEvent();

  @override
  List<Object?> get props => [];
}

class LoadSystemStatusEvent extends MonitoringEvent {
  const LoadSystemStatusEvent();
}

class LoadSystemHealthCheckEvent extends MonitoringEvent {
  const LoadSystemHealthCheckEvent();
}

class LoadRealTimeMetricsEvent extends MonitoringEvent {
  const LoadRealTimeMetricsEvent();
}

class LoadMetricsTrendEvent extends MonitoringEvent {
  const LoadMetricsTrendEvent();
}

class RefreshMonitoringDataEvent extends MonitoringEvent {
  const RefreshMonitoringDataEvent();
}

class ExportMonitoringReportEvent extends MonitoringEvent {
  final String format;

  const ExportMonitoringReportEvent({required this.format});

  @override
  List<Object?> get props => [format];
}
