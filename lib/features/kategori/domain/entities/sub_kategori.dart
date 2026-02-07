import 'package:equatable/equatable.dart';

class SubKategori extends Equatable {
  final String id;
  final String kategoriId;
  final String? kategoriNama;
  final String? kategoriKode;
  final String kode;
  final String nama;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;
  final String? deletedBy;
  final int alatCount;

  const SubKategori({
    required this.id,
    required this.kategoriId,
    this.kategoriNama,
    this.kategoriKode,
    required this.kode,
    required this.nama,
    required this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.deletedBy,
    this.alatCount = 0,
  });

  factory SubKategori.create({
    required String kategoriId,
    required String kode,
    required String nama,
  }) {
    return SubKategori(
      id: '',
      kategoriId: kategoriId,
      kode: kode,
      nama: nama,
      createdAt: DateTime.now(),
    );
  }

  SubKategori copyWith({
    String? id,
    String? kategoriId,
    String? kategoriNama,
    String? kategoriKode,
    String? kode,
    String? nama,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    String? deletedBy,
    int? alatCount,
  }) {
    return SubKategori(
      id: id ?? this.id,
      kategoriId: kategoriId ?? this.kategoriId,
      kategoriNama: kategoriNama ?? this.kategoriNama,
      kategoriKode: kategoriKode ?? this.kategoriKode,
      kode: kode ?? this.kode,
      nama: nama ?? this.nama,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      deletedBy: deletedBy ?? this.deletedBy,
      alatCount: alatCount ?? this.alatCount,
    );
  }

  bool get isDeleted => deletedAt != null;
  bool get hasAlat => alatCount > 0;

  @override
  List<Object?> get props => [
    id,
    kategoriId,
    kode,
    nama,
    createdAt,
    alatCount,
  ];
}