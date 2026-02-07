import 'package:peminjaman_alat_app/features/alat/domain/entities/alat.dart';
import 'package:peminjaman_alat_app/features/alat/data/models/alat_model.dart';

class AlatDto {
  final String id;
  final String kode;
  final String nama;
  final String subKategoriId;
  final String? subKategoriNama;
  final String? kategoriNama;
  final String kondisi;
  final String status;
  final int hargaPerkiraan;
  final String? lokasi;
  final String? fotoUrl;
  final String createdAt;
  final String? updatedAt;
  final String? deletedAt;
  final String? deletedBy;

  AlatDto({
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

  factory AlatDto.fromJson(Map<String, dynamic> json) {
    return AlatDto(
      id: json['id_alat'] ?? json['id'] ?? '',
      kode: json['kode'] ?? '',
      nama: json['nama'] ?? '',
      subKategoriId: json['sub_kategori_id'] ?? '',
      subKategoriNama: json['sub_kategori_nama'],
      kategoriNama: json['kategori_nama'],
      kondisi: json['kondisi'] ?? 'baik',
      status: json['status'] ?? 'tersedia',
      hargaPerkiraan: json['harga_perkiraan'] ?? 0,
      lokasi: json['lokasi'],
      fotoUrl: json['foto_url'],
      createdAt: json['created_at'] ?? DateTime.now().toIso8601String(),
      updatedAt: json['updated_at'],
      deletedAt: json['deleted_at'],
      deletedBy: json['deleted_by'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_alat': id,
      'kode': kode,
      'nama': nama,
      'sub_kategori_id': subKategoriId,
      'kondisi': kondisi,
      'status': status,
      'harga_perkiraan': hargaPerkiraan,
      'lokasi': lokasi,
      'foto_url': fotoUrl,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'deleted_at': deletedAt,
      'deleted_by': deletedBy,
    };
  }

  AlatModel toModel() {
    return AlatModel(
      id: id,
      kode: kode,
      nama: nama,
      subKategoriId: subKategoriId,
      subKategoriNama: subKategoriNama,
      kategoriNama: kategoriNama,
      kondisi: Alat.fromKondisiString(kondisi),
      status: Alat.fromStatusString(status),
      hargaPerkiraan: hargaPerkiraan,
      lokasi: lokasi,
      fotoUrl: fotoUrl,
      createdAt: DateTime.parse(createdAt),
      updatedAt: updatedAt != null ? DateTime.parse(updatedAt!) : null,
      deletedAt: deletedAt != null ? DateTime.parse(deletedAt!) : null,
      deletedBy: deletedBy,
    );
  }

  factory AlatDto.fromEntity(Alat entity) {
    return AlatDto(
      id: entity.id,
      kode: entity.kode,
      nama: entity.nama,
      subKategoriId: entity.subKategoriId,
      subKategoriNama: entity.subKategoriNama,
      kategoriNama: entity.kategoriNama,
      kondisi: entity.kondisiString,
      status: entity.statusString,
      hargaPerkiraan: entity.hargaPerkiraan,
      lokasi: entity.lokasi,
      fotoUrl: entity.fotoUrl,
      createdAt: entity.createdAt.toIso8601String(),
      updatedAt: entity.updatedAt?.toIso8601String(),
      deletedAt: entity.deletedAt?.toIso8601String(),
      deletedBy: entity.deletedBy,
    );
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'nama': nama,
      'sub_kategori_id': subKategoriId,
      'kondisi': kondisi,
      'status': status,
      'harga_perkiraan': hargaPerkiraan,
      'lokasi': lokasi,
      'foto_url': fotoUrl,
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'nama': nama,
      'sub_kategori_id': subKategoriId,
      'kondisi': kondisi,
      'status': status,
      'harga_perkiraan': hargaPerkiraan,
      'lokasi': lokasi,
      'foto_url': fotoUrl,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }
}
