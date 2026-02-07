import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum KondisiAlat { baik, rusak, hilang }

enum StatusAlat { tersedia, dipesan, dipinjam, perbaikan, tidak_tersedia }

class Alat extends Equatable {
  final String id;
  final String kode;
  final String nama;
  final String subKategoriId;
  final String? subKategoriNama;
  final String? kategoriNama;
  final KondisiAlat kondisi;
  final StatusAlat status;
  final int hargaPerkiraan;
  final String? lokasi;
  final String? fotoUrl;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;
  final String? deletedBy;

  const Alat({
    required this.id,
    required this.kode,
    required this.nama,
    required this.subKategoriId,
    this.subKategoriNama,
    this.kategoriNama,
    required this.kondisi,
    required this.status,
    required this.hargaPerkiraan,
    this.lokasi,
    this.fotoUrl,
    required this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.deletedBy,
  });

  static KondisiAlat fromKondisiString(String kondisi) {
    switch (kondisi) {
      case 'rusak':
        return KondisiAlat.rusak;
      case 'hilang':
        return KondisiAlat.hilang;
      default:
        return KondisiAlat.baik;
    }
  }

  static StatusAlat fromStatusString(String status) {
    switch (status) {
      case 'dipesan':
        return StatusAlat.dipesan;
      case 'dipinjam':
        return StatusAlat.dipinjam;
      case 'perbaikan':
        return StatusAlat.perbaikan;
      case 'tidak_tersedia':
        return StatusAlat.tidak_tersedia;
      default:
        return StatusAlat.tersedia;
    }
  }

  String get kondisiString {
    switch (kondisi) {
      case KondisiAlat.rusak:
        return 'rusak';
      case KondisiAlat.hilang:
        return 'hilang';
      default:
        return 'baik';
    }
  }

  String get statusString {
    switch (status) {
      case StatusAlat.dipesan:
        return 'dipesan';
      case StatusAlat.dipinjam:
        return 'dipinjam';
      case StatusAlat.perbaikan:
        return 'perbaikan';
      case StatusAlat.tidak_tersedia:
        return 'tidak_tersedia';
      default:
        return 'tersedia';
    }
  }

  String get statusDisplay {
    switch (status) {
      case StatusAlat.tersedia:
        return 'Tersedia';
      case StatusAlat.dipesan:
        return 'Dipesan';
      case StatusAlat.dipinjam:
        return 'Dipinjam';
      case StatusAlat.perbaikan:
        return 'Perbaikan';
      case StatusAlat.tidak_tersedia:
        return 'Tidak Tersedia';
    }
  }

  String get kondisiDisplay {
    switch (kondisi) {
      case KondisiAlat.baik:
        return 'Baik';
      case KondisiAlat.rusak:
        return 'Rusak';
      case KondisiAlat.hilang:
        return 'Hilang';
    }
  }

  Color get statusColor {
    switch (status) {
      case StatusAlat.tersedia:
        return Colors.green;
      case StatusAlat.dipesan:
        return Colors.orange;
      case StatusAlat.dipinjam:
        return Colors.blue;
      case StatusAlat.perbaikan:
        return Colors.red;
      case StatusAlat.tidak_tersedia:
        return Colors.grey;
    }
  }

  Color get kondisiColor {
    switch (kondisi) {
      case KondisiAlat.baik:
        return Colors.green;
      case KondisiAlat.rusak:
        return Colors.orange;
      case KondisiAlat.hilang:
        return Colors.red;
    }
  }

  // Helper getters for UI
  bool get isAvailable => status == StatusAlat.tersedia;
  String get statusText => statusDisplay;

  bool get canEdit => status != StatusAlat.dipinjam;
  bool get canDelete =>
      status == StatusAlat.tersedia && kondisi == KondisiAlat.baik;

  Alat copyWith({
    String? id,
    String? kode,
    String? nama,
    String? subKategoriId,
    String? subKategoriNama,
    String? kategoriNama,
    KondisiAlat? kondisi,
    StatusAlat? status,
    int? hargaPerkiraan,
    String? lokasi,
    String? fotoUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    String? deletedBy,
  }) {
    return Alat(
      id: id ?? this.id,
      kode: kode ?? this.kode,
      nama: nama ?? this.nama,
      subKategoriId: subKategoriId ?? this.subKategoriId,
      subKategoriNama: subKategoriNama ?? this.subKategoriNama,
      kategoriNama: kategoriNama ?? this.kategoriNama,
      kondisi: kondisi ?? this.kondisi,
      status: status ?? this.status,
      hargaPerkiraan: hargaPerkiraan ?? this.hargaPerkiraan,
      lokasi: lokasi ?? this.lokasi,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      deletedBy: deletedBy ?? this.deletedBy,
    );
  }

  @override
  List<Object?> get props => [
    id,
    kode,
    nama,
    subKategoriId,
    kondisi,
    status,
    hargaPerkiraan,
    createdAt,
  ];
}
