import 'package:equatable/equatable.dart';
import 'report_filter.dart';

class ReportData extends Equatable {
  final String id;
  final String code;
  final String name;
  final DateTime date;
  final String status;
  final String? petugasName;
  final double amount;
  final String? category;
  final int? daysLate;
  final String? actionType;

  const ReportData({
    required this.id,
    required this.code,
    required this.name,
    required this.date,
    required this.status,
    this.petugasName,
    this.amount = 0,
    this.category,
    this.daysLate,
    this.actionType,
  });

  factory ReportData.fromJson(Map<String, dynamic> json, ReportType type) {
    switch (type) {
      case ReportType.loan:
        return ReportData(
          id: json['id_peminjaman'] ?? json['id'],
          code: json['kode_peminjaman'] ?? '',
          name: json['nama_peminjam'] ?? json['email_peminjam'] ?? '',
          date: DateTime.parse(json['created_at']),
          status: json['status'] ?? '',
          petugasName: json['nama_petugas'],
        );
      case ReportType.return_:
        return ReportData(
          id: json['id_pengembalian_item'] ?? json['id'],
          code: json['kode_alat'] ?? '',
          name: json['nama_alat'] ?? '',
          date: DateTime.parse(json['dikembalikan_pada']),
          status: json['kondisi_kembali'] ?? '',
          daysLate: json['terlambat_hari'] ?? 0,
          amount: (json['total_denda'] ?? 0).toDouble(),
        );
      case ReportType.fine:
        return ReportData(
          id: json['id_pengembalian_item'] ?? json['id'],
          code: json['kode_peminjaman'] ?? '',
          name: json['nama_peminjam'] ?? '',
          date: DateTime.parse(json['created_at']),
          status: json['status'] ?? '',
          amount: (json['total_denda'] ?? 0).toDouble(),
          daysLate: json['terlambat_hari'] ?? 0,
        );
      case ReportType.activity:
        return ReportData(
          id: json['id_log'] ?? json['id'],
          code: json['aksi'] ?? '',
          name: json['user_display_name'] ?? json['user_email'] ?? '',
          date: DateTime.parse(json['waktu'] ?? json['created_at']),
          status: json['tabel_target'] ?? '',
          actionType: json['aksi'],
          petugasName: json['user_display_name'],
        );
    }
  }

  @override
  List<Object?> get props => [id, code, name, date, status, amount];
}
