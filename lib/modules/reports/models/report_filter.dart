import 'package:equatable/equatable.dart';

enum ReportType { loan, return_, fine, activity }

class ReportFilter extends Equatable {
  final DateTime startDate;
  final DateTime endDate;
  final List<String>? statuses;
  final String? petugasId;
  final String? alatId;
  final String? kategoriId;
  final ReportType reportType;

  const ReportFilter({
    required this.startDate,
    required this.endDate,
    this.statuses,
    this.petugasId,
    this.alatId,
    this.kategoriId,
    required this.reportType,
  });

  factory ReportFilter.defaultFilter(ReportType type) {
    final now = DateTime.now();
    return ReportFilter(
      startDate: DateTime(now.year, now.month, 1),
      endDate: DateTime(now.year, now.month + 1, 0),
      reportType: type,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'statuses': statuses,
      'petugas_id': petugasId,
      'alat_id': alatId,
      'kategori_id': kategoriId,
      'report_type': reportType.name,
    };
  }

  ReportFilter copyWith({
    DateTime? startDate,
    DateTime? endDate,
    List<String>? statuses,
    String? petugasId,
    String? alatId,
    String? kategoriId,
    ReportType? reportType,
  }) {
    return ReportFilter(
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      statuses: statuses ?? this.statuses,
      petugasId: petugasId ?? this.petugasId,
      alatId: alatId ?? this.alatId,
      kategoriId: kategoriId ?? this.kategoriId,
      reportType: reportType ?? this.reportType,
    );
  }

  @override
  List<Object?> get props => [
    startDate,
    endDate,
    statuses,
    petugasId,
    alatId,
    kategoriId,
    reportType,
  ];
}