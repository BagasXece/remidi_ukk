import 'package:equatable/equatable.dart';

class Kategori extends Equatable {
  final String id;
  final String kode;
  final String nama;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;
  final String? deletedBy;
  final int subKategoriCount;

  const Kategori({
    required this.id,
    required this.kode,
    required this.nama,
    required this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.deletedBy,
    this.subKategoriCount = 0,
  });

  factory Kategori.create({
    required String kode,
    required String nama,
  }) {
    return Kategori(
      id: '',
      kode: kode,
      nama: nama,
      createdAt: DateTime.now(),
    );
  }

  Kategori copyWith({
    String? id,
    String? kode,
    String? nama,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    String? deletedBy,
    int? subKategoriCount,
  }) {
    return Kategori(
      id: id ?? this.id,
      kode: kode ?? this.kode,
      nama: nama ?? this.nama,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      deletedBy: deletedBy ?? this.deletedBy,
      subKategoriCount: subKategoriCount ?? this.subKategoriCount,
    );
  }

  bool get isDeleted => deletedAt != null;
  bool get hasSubKategori => subKategoriCount > 0;

  @override
  List<Object?> get props => [
    id,
    kode,
    nama,
    createdAt,
    subKategoriCount,
  ];
}