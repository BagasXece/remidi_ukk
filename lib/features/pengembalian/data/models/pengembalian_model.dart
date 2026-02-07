import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum KondisiKembali { baik, rusak, hilang }

class PeminjamanAktif extends Equatable {
  final String id;
  final String kodePeminjaman;
  final String peminjamId;
  final String peminjamNama;
  final String peminjamEmail;
  final DateTime createdAt;
  final DateTime? disetujuiPada;
  final List<PeminjamanItemAktif> items;

  const PeminjamanAktif({
    required this.id,
    required this.kodePeminjaman,
    required this.peminjamId,
    required this.peminjamNama,
    required this.peminjamEmail,
    required this.createdAt,
    this.disetujuiPada,
    required this.items,
  });

  factory PeminjamanAktif.fromJson(Map<String, dynamic> json) {
    return PeminjamanAktif(
      id: json['id_peminjaman'] ?? json['id'],
      kodePeminjaman: json['kode_peminjaman'],
      peminjamId: json['peminjam_id'],
      peminjamNama: json['nama_peminjam'] ?? 'Tidak diketahui',
      peminjamEmail: json['email_peminjam'] ?? 'tidak diketahui',
      createdAt: DateTime.parse(json['created_at']),
      disetujuiPada: json['disetujui_pada'] != null
          ? DateTime.parse(json['disetujui_pada'])
          : null,
      items: (json['items'] as List<dynamic>)
          .map((item) => PeminjamanItemAktif.fromJson(item))
          .toList(),
    );
  }

  bool get hasTerlambat => items.any((item) => item.isTerlambat);
  bool get semuaItemDipinjam => items.every((item) => item.isDipinjam);
  DateTime? get jatuhTempoTerkini {
    if (items.isEmpty) return null;
    return items.map((item) => item.jatuhTempo).reduce(
      (a, b) => a.isAfter(b) ? a : b
    );
  }

  String get createdAtText => DateFormat('dd MMM yyyy HH:mm').format(createdAt);
  String? get disetujuiPadaText => disetujuiPada != null 
      ? DateFormat('dd MMM yyyy HH:mm').format(disetujuiPada!)
      : null;

  @override
  List<Object?> get props => [
    id,
    kodePeminjaman,
    peminjamId,
    items,
  ];
}

class PeminjamanItemAktif extends Equatable {
  final String id;
  final String peminjamanId;
  final String alatId;
  final String alatKode;
  final String alatNama;
  final String subKategori;
  final String kategori;
  final int hargaPerkiraan;
  final DateTime jatuhTempo;
  final DateTime createdAt;
  final int perpanjanganKe;
  final bool isDipinjam;

  const PeminjamanItemAktif({
    required this.id,
    required this.peminjamanId,
    required this.alatId,
    required this.alatKode,
    required this.alatNama,
    required this.subKategori,
    required this.kategori,
    required this.hargaPerkiraan,
    required this.jatuhTempo,
    required this.createdAt,
    this.perpanjanganKe = 0,
    this.isDipinjam = true,
  });

  factory PeminjamanItemAktif.fromJson(Map<String, dynamic> json) {
    return PeminjamanItemAktif(
      id: json['id_peminjaman_item'] ?? json['id'],
      peminjamanId: json['peminjaman_id'],
      alatId: json['alat_id'],
      alatKode: json['alat_kode'] ?? json['kode'],
      alatNama: json['alat_nama'] ?? json['nama'],
      subKategori: json['sub_kategori'] ?? 'Tidak diketahui',
      kategori: json['kategori'] ?? 'Tidak diketahui',
      hargaPerkiraan: json['harga_perkiraan'] ?? 0,
      jatuhTempo: DateTime.parse(json['jatuh_tempo']),
      createdAt: DateTime.parse(json['created_at']),
      perpanjanganKe: json['perpanjangan_ke'] ?? 0,
      isDipinjam: json['status'] == 'dipinjam',
    );
  }

  bool get isTerlambat => DateTime.now().isAfter(jatuhTempo);
  int get hariTerlambat {
    if (!isTerlambat) return 0;
    final now = DateTime.now();
    return now.difference(jatuhTempo).inDays;
  }

  String get jatuhTempoText => DateFormat('dd MMM yyyy').format(jatuhTempo);
  String get createdAtText => DateFormat('dd MMM yyyy').format(createdAt);

  String get statusText => isDipinjam 
      ? (isTerlambat ? 'Terlambat $hariTerlambat hari' : 'Dipinjam')
      : 'Dikembalikan';

  Color get statusColor {
    if (!isDipinjam) return Colors.green;
    return isTerlambat ? Colors.red : Colors.orange;
  }

  @override
  List<Object?> get props => [
    id,
    alatId,
    jatuhTempo,
    isDipinjam,
  ];
}