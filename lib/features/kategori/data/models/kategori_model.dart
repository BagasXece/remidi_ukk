import 'package:peminjaman_alat_app/features/kategori/domain/entities/kategori.dart';

class KategoriModel extends Kategori {
  const KategoriModel({
    required String id,
    required String kode,
    required String nama,
    required DateTime createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    String? deletedBy,
    int subKategoriCount = 0,
  }) : super(
    id: id,
    kode: kode,
    nama: nama,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: deletedAt,
    deletedBy: deletedBy,
    subKategoriCount: subKategoriCount,
  );

  factory KategoriModel.fromJson(Map<String, dynamic> json) {
    return KategoriModel(
      id: json['id_kategori'] ?? json['id'],
      kode: json['kode'],
      nama: json['nama'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
      deletedAt: json['deleted_at'] != null ? DateTime.parse(json['deleted_at']) : null,
      deletedBy: json['deleted_by'],
      subKategoriCount: json['sub_kategori_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_kategori': id,
      'kode': kode,
      'nama': nama,
      'created_at': createdAt.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (deletedAt != null) 'deleted_at': deletedAt!.toIso8601String(),
      if (deletedBy != null) 'deleted_by': deletedBy,
    };
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'kode': kode,
      'nama': nama,
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'kode': kode,
      'nama': nama,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }
}