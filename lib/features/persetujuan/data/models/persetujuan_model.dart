import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:peminjaman_alat_app/models/user_model.dart';
import '../../../peminjaman/data/models/peminjaman_model.dart';
import 'package:peminjaman_alat_app/features/peminjaman/domain/entities/peminjaman_status.dart';

class PeminjamanDetail extends Equatable {
  final String id;
  final String kodePeminjaman;
  final AppUser peminjam;
  final PeminjamanStatus status;
  final String? disetujuiOleh;
  final DateTime? disetujuiPada;
  final DateTime createdAt;
  final List<PeminjamanItemDetail> items;

  const PeminjamanDetail({
    required this.id,
    required this.kodePeminjaman,
    required this.peminjam,
    required this.status,
    this.disetujuiOleh,
    this.disetujuiPada,
    required this.createdAt,
    required this.items,
  });

  factory PeminjamanDetail.fromJson(Map<String, dynamic> json) {
    return PeminjamanDetail(
      id: json['id_peminjaman'] ?? json['id'],
      kodePeminjaman: json['kode_peminjaman'],
      peminjam: AppUser.fromJson(json['peminjam']),
      status: _parseStatus(json['status']),
      disetujuiOleh: json['disetujui_oleh'],
      disetujuiPada: json['disetujui_pada'] != null
          ? DateTime.parse(json['disetujui_pada'])
          : null,
      createdAt: DateTime.parse(json['created_at']),
      items: (json['items'] as List<dynamic>)
          .map((item) => PeminjamanItemDetail.fromJson(item))
          .toList(),
    );
  }

  static PeminjamanStatus _parseStatus(String status) {
    switch (status) {
      case 'disetujui':
        return PeminjamanStatus.disetujui;
      case 'ditolak':
        return PeminjamanStatus.ditolak;
      case 'dibatalkan':
        return PeminjamanStatus.dibatalkan;
      case 'selesai':
        return PeminjamanStatus.selesai;
      default:
        return PeminjamanStatus.menunggu;
    }
  }

  String get statusText => status.displayName;
  Color get statusColor => status.color;

  bool get isMenunggu => status == PeminjamanStatus.menunggu;
  bool get isDisetujui => status == PeminjamanStatus.disetujui;
  bool get isDitolak => status == PeminjamanStatus.ditolak;

  DateTime get createdAtFormatted => createdAt.toLocal();
  String get createdAtText =>
      DateFormat('dd MMM yyyy HH:mm').format(createdAtFormatted);

  @override
  List<Object?> get props => [id, kodePeminjaman, status, createdAt, items];
}

class PeminjamanItemDetail extends Equatable {
  final String id;
  final String alatId;
  final String alatKode;
  final String alatNama;
  final String subKategori;
  final String kategori;
  final int hargaPerkiraan;
  final DateTime jatuhTempo;
  final PeminjamanItemStatus status;
  final int perpanjanganKe;

  const PeminjamanItemDetail({
    required this.id,
    required this.alatId,
    required this.alatKode,
    required this.alatNama,
    required this.subKategori,
    required this.kategori,
    required this.hargaPerkiraan,
    required this.jatuhTempo,
    required this.status,
    this.perpanjanganKe = 0,
  });

  factory PeminjamanItemDetail.fromJson(Map<String, dynamic> json) {
    return PeminjamanItemDetail(
      id: json['id_peminjaman_item'] ?? json['id'],
      alatId: json['alat_id'],
      alatKode: json['alat_kode'] ?? json['kode'],
      alatNama: json['alat_nama'] ?? json['nama'],
      subKategori: json['sub_kategori'] ?? 'Tidak diketahui',
      kategori: json['kategori'] ?? 'Tidak diketahui',
      hargaPerkiraan: json['harga_perkiraan'] ?? 0,
      jatuhTempo: DateTime.parse(json['jatuh_tempo']),
      status: _parseStatus(json['status']),
      perpanjanganKe: json['perpanjangan_ke'] ?? 0,
    );
  }

  static PeminjamanItemStatus _parseStatus(String status) {
    switch (status) {
      case 'dipinjam':
        return PeminjamanItemStatus.dipinjam;
      case 'dikembalikan':
        return PeminjamanItemStatus.dikembalikan;
      case 'dibatalkan':
        return PeminjamanItemStatus.dibatalkan;
      default:
        return PeminjamanItemStatus.menunggu;
    }
  }

  String get statusText => status.displayName;

  String get jatuhTempoText =>
      DateFormat('dd MMM yyyy').format(jatuhTempo.toLocal());

  int get sisaHari {
    final now = DateTime.now();
    final difference = jatuhTempo.difference(now);
    return difference.inDays;
  }

  String get sisaHariText {
    final days = sisaHari;
    if (days > 0) {
      return '$days hari lagi';
    } else if (days == 0) {
      return 'Hari ini';
    } else {
      return 'Terlambat ${days.abs()} hari';
    }
  }

  Color get sisaHariColor {
    final days = sisaHari;
    if (days > 7) return Colors.green;
    if (days > 3) return Colors.orange;
    return Colors.red;
  }

  @override
  List<Object?> get props => [id, alatId, status, jatuhTempo];
}

class ApprovalStats {
  final int totalMenunggu;
  final int totalDisetujui;
  final int totalDitolak;
  final int totalSelesai;

  const ApprovalStats({
    required this.totalMenunggu,
    required this.totalDisetujui,
    required this.totalDitolak,
    required this.totalSelesai,
  });

  factory ApprovalStats.fromJson(Map<String, dynamic> json) {
    return ApprovalStats(
      totalMenunggu: json['total_menunggu'] ?? 0,
      totalDisetujui: json['total_disetujui'] ?? 0,
      totalDitolak: json['total_ditolak'] ?? 0,
      totalSelesai: json['total_selesai'] ?? 0,
    );
  }

  int get total => totalMenunggu + totalDisetujui + totalDitolak + totalSelesai;
}
