import 'package:peminjaman_alat_app/features/kategori/domain/entities/sub_kategori.dart';

class SubKategoriModel extends SubKategori {
  const SubKategoriModel({
    required String id,
    required String kategoriId,
    String? kategoriNama,
    String? kategoriKode,
    required String kode,
    required String nama,
    required DateTime createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    String? deletedBy,
    int alatCount = 0,
  }) : super(
    id: id,
    kategoriId: kategoriId,
    kategoriNama: kategoriNama,
    kategoriKode: kategoriKode,
    kode: kode,
    nama: nama,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: deletedAt,
    deletedBy: deletedBy,
    alatCount: alatCount,
  );

  factory SubKategoriModel.fromJson(Map<String, dynamic> json) {
    return SubKategoriModel(
      id: json['id_sub_kategori'] ?? json['id'],
      kategoriId: json['kategori_id'],
      kategoriNama: json['kategori_nama'],
      kategoriKode: json['kategori_kode'],
      kode: json['kode'],
      nama: json['nama'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
      deletedAt: json['deleted_at'] != null ? DateTime.parse(json['deleted_at']) : null,
      deletedBy: json['deleted_by'],
      alatCount: json['alat_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_sub_kategori': id,
      'kategori_id': kategoriId,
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
      'kategori_id': kategoriId,
      'kode': kode,
      'nama': nama,
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'kategori_id': kategoriId,
      'kode': kode,
      'nama': nama,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }
}