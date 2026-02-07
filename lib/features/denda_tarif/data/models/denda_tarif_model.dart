import 'package:peminjaman_alat_app/features/denda_tarif/domain/entities/denda_tarif.dart';

class DendaTarifModel extends DendaTarif {
  const DendaTarifModel({
    required String id,
    required String subKategoriId,
    String? subKategoriNama,
    String? kategoriNama,
    required JenisDenda jenisDenda,
    required int tarif,
    String? keterangan,
    required DateTime createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    String? createdBy,
    String? updatedBy,
    String? deletedBy,
  }) : super(
         id: id,
         subKategoriId: subKategoriId,
         subKategoriNama: subKategoriNama,
         kategoriNama: kategoriNama,
         jenisDenda: jenisDenda,
         tarif: tarif,
         keterangan: keterangan,
         createdAt: createdAt,
         updatedAt: updatedAt,
         deletedAt: deletedAt,
         createdBy: createdBy,
         updatedBy: updatedBy,
         deletedBy: deletedBy,
       );

  factory DendaTarifModel.fromJson(Map<String, dynamic> json) {
    return DendaTarifModel(
      id: json['id_denda_tarif'] ?? json['id'],
      subKategoriId: json['sub_kategori_id'],
      subKategoriNama:
          json['sub_kategori_nama'] ?? (json['sub_kategori_alat']?['nama']),
      kategoriNama:
          json['kategori_nama'] ??
          (json['sub_kategori_alat']?['kategori_alat']?['nama']),
      jenisDenda: JenisDendaExtension.fromString(json['jenis_denda']),
      tarif: json['tarif'] ?? 0,
      keterangan: json['keterangan'],
      createdAt: DateTime.parse(json['created_at']).toLocal(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at']).toLocal()
          : null,
      deletedAt: json['deleted_at'] != null
          ? DateTime.parse(json['deleted_at']).toLocal()
          : null,
      createdBy: json['created_by'],
      updatedBy: json['updated_by'],
      deletedBy: json['deleted_by'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sub_kategori_id': subKategoriId,
      'jenis_denda': jenisDenda.value,
      'tarif': tarif,
      'keterangan': keterangan,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'sub_kategori_id': subKategoriId,
      'jenis_denda': jenisDenda.value,
      'tarif': tarif,
      'keterangan': keterangan,
    };
  }
}
