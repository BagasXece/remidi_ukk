import 'package:equatable/equatable.dart';
import '../data/models/filter_model.dart';

abstract class LogEvent extends Equatable {
  const LogEvent();

  @override
  List<Object> get props => [];
}

class LoadLogsEvent extends LogEvent {
  final LogFilter filter;
  
  const LoadLogsEvent({required this.filter});

  @override
  List<Object> get props => [filter];
}

class ApplyFilterEvent extends LogEvent {
  final LogFilter filter;
  
  const ApplyFilterEvent({required this.filter});

  @override
  List<Object> get props => [filter];
}

class SearchLogsEvent extends LogEvent {
  final String query;
  
  const SearchLogsEvent(this.query);

  @override
  List<Object> get props => [query];
}

class LoadMoreLogsEvent extends LogEvent {
  const LoadMoreLogsEvent();
}

class ResetFilterEvent extends LogEvent {
  const ResetFilterEvent();
}

class LoadFilterOptionsEvent extends LogEvent {
  const LoadFilterOptionsEvent();
}

class LoadLogStatsEvent extends LogEvent {
  final DateTime? startDate;
  final DateTime? endDate;
  
  const LoadLogStatsEvent({this.startDate, this.endDate});

  @override
  List<Object> get props => [startDate ?? DateTime(0), endDate ?? DateTime(0)];
}

class ExportLogsEvent extends LogEvent {
  final LogFilter filter;
  final String format;
  
  const ExportLogsEvent({
    required this.filter,
    this.format = 'csv',
  });

  @override
  List<Object> get props => [filter, format];
}

class ViewLogDetailEvent extends LogEvent {
  final String logId;
  
  const ViewLogDetailEvent(this.logId);

  @override
  List<Object> get props => [logId];
}