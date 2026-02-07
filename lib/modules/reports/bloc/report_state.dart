import 'package:equatable/equatable.dart';
import '../models/report_data.dart';
import '../models/report_summary.dart';
import '../models/report_filter.dart';

enum ReportStatus { initial, loading, success, error, exporting }

class ReportState extends Equatable {
  final ReportStatus status;
  final List<ReportData> data;
  final ReportSummary? summary;
  final ReportFilter filter;
  final String? errorMessage;
  final String? exportUrl;

  const ReportState({
    this.status = ReportStatus.initial,
    this.data = const [],
    this.summary,
    required this.filter,
    this.errorMessage,
    this.exportUrl,
  });

  factory ReportState.initial(ReportFilter filter) {
    return ReportState(
      status: ReportStatus.initial,
      filter: filter,
      data: const [],
    );
  }

  factory ReportState.loading(ReportFilter filter) {
    return ReportState(
      status: ReportStatus.loading,
      filter: filter,
      data: const [],
    );
  }

  factory ReportState.success({
    required ReportFilter filter,
    required List<ReportData> data,
    ReportSummary? summary,
  }) {
    return ReportState(
      status: ReportStatus.success,
      filter: filter,
      data: data,
      summary: summary,
    );
  }

  factory ReportState.error({
    required ReportFilter filter,
    required String errorMessage,
  }) {
    return ReportState(
      status: ReportStatus.error,
      filter: filter,
      data: const [],
      errorMessage: errorMessage,
    );
  }

  factory ReportState.exporting({
    required ReportFilter filter,
    required List<ReportData> data,
  }) {
    return ReportState(
      status: ReportStatus.exporting,
      filter: filter,
      data: data,
    );
  }

  factory ReportState.exported({
    required ReportFilter filter,
    required List<ReportData> data,
    required String exportUrl,
  }) {
    return ReportState(
      status: ReportStatus.success,
      filter: filter,
      data: data,
      exportUrl: exportUrl,
    );
  }

  @override
  List<Object?> get props => [
    status,
    data,
    summary,
    filter,
    errorMessage,
    exportUrl,
  ];

  ReportState copyWith({
    ReportStatus? status,
    List<ReportData>? data,
    ReportSummary? summary,
    ReportFilter? filter,
    String? errorMessage,
    String? exportUrl,
  }) {
    return ReportState(
      status: status ?? this.status,
      data: data ?? this.data,
      summary: summary ?? this.summary,
      filter: filter ?? this.filter,
      errorMessage: errorMessage ?? this.errorMessage,
      exportUrl: exportUrl ?? this.exportUrl,
    );
  }
}