import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DendaDetail extends Equatable {
  final String peminjamanItemId;
  final int terlambatHari;
  final int tarifPerHari;
  final int dendaTerlambat;
  final int dendaKondisi;
  final int totalDenda;
  final int hargaAlat;
  final int maxDendaCap;
  final DateTime jatuhTempo;
  final DateTime waktuKembali;
  final String kondisiKembali;
  final String? catatan;

  const DendaDetail({
    required this.peminjamanItemId,
    required this.terlambatHari,
    required this.tarifPerHari,
    required this.dendaTerlambat,
    required this.dendaKondisi,
    required this.totalDenda,
    required this.hargaAlat,
    required this.maxDendaCap,
    required this.jatuhTempo,
    required this.waktuKembali,
    required this.kondisiKembali,
    this.catatan,
  });

  factory DendaDetail.fromJson(Map<String, dynamic> json) {
    return DendaDetail(
      peminjamanItemId: json['peminjaman_item_id'] ?? json['id'],
      terlambatHari: json['terlambat_hari'] ?? 0,
      tarifPerHari: json['tarif_per_hari'] ?? 0,
      dendaTerlambat: json['denda_terlambat'] ?? 0,
      dendaKondisi: json['denda_kondisi'] ?? 0,
      totalDenda: json['total_denda'] ?? 0,
      hargaAlat: json['harga_alat'] ?? 0,
      maxDendaCap: json['max_denda_cap'] ?? 0,
      jatuhTempo: DateTime.parse(json['jatuh_tempo']),
      waktuKembali: DateTime.parse(json['waktu_kembali']),
      kondisiKembali: json['kondisi_kembali'] ?? 'baik',
      catatan: json['catatan'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'peminjaman_item_id': peminjamanItemId,
      'terlambat_hari': terlambatHari,
      'tarif_per_hari': tarifPerHari,
      'denda_terlambat': dendaTerlambat,
      'denda_kondisi': dendaKondisi,
      'total_denda': totalDenda,
      'harga_alat': hargaAlat,
      'max_denda_cap': maxDendaCap,
      'jatuh_tempo': jatuhTempo.toIso8601String(),
      'waktu_kembali': waktuKembali.toIso8601String(),
      'kondisi_kembali': kondisiKembali,
      'catatan': catatan,
    };
  }

  bool get adaDenda => totalDenda > 0;
  bool get hanyaTerlambat => dendaTerlambat > 0 && dendaKondisi == 0;
  bool get hanyaKondisi => dendaKondisi > 0 && dendaTerlambat == 0;
  bool get kombinasi => dendaTerlambat > 0 && dendaKondisi > 0;

  String get kondisiKembaliText {
    switch (kondisiKembali) {
      case 'rusak':
        return 'Rusak';
      case 'hilang':
        return 'Hilang';
      default:
        return 'Baik';
    }
  }

  Color get kondisiColor {
    switch (kondisiKembali) {
      case 'rusak':
        return Colors.orange;
      case 'hilang':
        return Colors.red;
      default:
        return Colors.green;
    }
  }

  double get persentaseDenda {
    if (hargaAlat <= 0) return 0;
    return (totalDenda / hargaAlat) * 100;
  }

  String get waktuKembaliText => DateFormat('dd MMM yyyy HH:mm').format(waktuKembali);
  String get jatuhTempoText => DateFormat('dd MMM yyyy HH:mm').format(jatuhTempo);

  @override
  List<Object?> get props => [
    peminjamanItemId,
    totalDenda,
    kondisiKembali,
    waktuKembali,
  ];
}

class PengembalianResult {
  final String peminjamanItemId;
  final String alatId;
  final String alatNama;
  final DateTime waktuKembali;
  final String kondisiKembali;
  final int totalDenda;
  final bool success;
  final String? message;
  final String? error;

  const PengembalianResult({
    required this.peminjamanItemId,
    required this.alatId,
    required this.alatNama,
    required this.waktuKembali,
    required this.kondisiKembali,
    required this.totalDenda,
    required this.success,
    this.message,
    this.error,
  });

  factory PengembalianResult.success({
    required String peminjamanItemId,
    required String alatId,
    required String alatNama,
    required DateTime waktuKembali,
    required String kondisiKembali,
    required int totalDenda,
    String? message,
  }) {
    return PengembalianResult(
      peminjamanItemId: peminjamanItemId,
      alatId: alatId,
      alatNama: alatNama,
      waktuKembali: waktuKembali,
      kondisiKembali: kondisiKembali,
      totalDenda: totalDenda,
      success: true,
      message: message,
    );
  }

  factory PengembalianResult.error({
    required String peminjamanItemId,
    required String error,
  }) {
    return PengembalianResult(
      peminjamanItemId: peminjamanItemId,
      alatId: '',
      alatNama: '',
      waktuKembali: DateTime.now(),
      kondisiKembali: 'baik',
      totalDenda: 0,
      success: false,
      error: error,
    );
  }
}