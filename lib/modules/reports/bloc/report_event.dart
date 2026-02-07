import 'package:equatable/equatable.dart';
import '../models/report_filter.dart';

abstract class ReportEvent extends Equatable {
  const ReportEvent();

  @override
  List<Object> get props => [];
}

class LoadReport extends ReportEvent {
  final ReportFilter filter;

  const LoadReport(this.filter);

  @override
  List<Object> get props => [filter];
}

class ChangeFilter extends ReportEvent {
  final ReportFilter filter;

  const ChangeFilter(this.filter);

  @override
  List<Object> get props => [filter];
}

class ResetFilter extends ReportEvent {
  final ReportType reportType;

  const ResetFilter(this.reportType);

  @override
  List<Object> get props => [reportType];
}

class ExportReport extends ReportEvent {
  final ReportFilter filter;
  final String format;

  const ExportReport(this.filter, this.format);

  @override
  List<Object> get props => [filter, format];
}

class ClearReport extends ReportEvent {
  const ClearReport();
}