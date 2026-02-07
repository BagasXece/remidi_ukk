import 'package:peminjaman_alat_app/features/peminjaman/domain/entities/peminjaman.dart';
import 'package:peminjaman_alat_app/features/peminjaman/domain/entities/peminjaman_item.dart';
import 'package:peminjaman_alat_app/features/peminjaman/domain/entities/peminjaman_status.dart';

class PeminjamanModel extends Peminjaman {
  const PeminjamanModel({
    required String id,
    required String kodePeminjaman,
    required String peminjamId,
    String? peminjamNama,
    String? peminjamEmail,
    required PeminjamanStatus status,
    String? disetujuiOleh,
    String? disetujuiOlehNama,
    DateTime? disetujuiPada,
    required DateTime createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    String? deletedBy,
    required int version,
    List<PeminjamanItem> items = const [],
    int totalItems = 0,
    int itemsDipinjam = 0,
    int itemsDikembalikan = 0,
    int itemsTerlambat = 0,
  }) : super(
    id: id,
    kodePeminjaman: kodePeminjaman,
    peminjamId: peminjamId,
    peminjamNama: peminjamNama,
    peminjamEmail: peminjamEmail,
    status: status,
    disetujuiOleh: disetujuiOleh,
    disetujuiOlehNama: disetujuiOlehNama,
    disetujuiPada: disetujuiPada,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: deletedAt,
    deletedBy: deletedBy,
    version: version,
    items: items,
    totalItems: totalItems,
    itemsDipinjam: itemsDipinjam,
    itemsDikembalikan: itemsDikembalikan,
    itemsTerlambat: itemsTerlambat,
  );

  factory PeminjamanModel.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['items'] as List<dynamic>?;
    final items = itemsJson?.map((item) => PeminjamanItemModel.fromJson(item)).toList() ?? [];

    final totalItems = items.length;
    final itemsDipinjam = items.where((item) => item.status == PeminjamanItemStatus.dipinjam).length;
    final itemsDikembalikan = items.where((item) => item.status == PeminjamanItemStatus.dikembalikan).length;
    final now = DateTime.now();
    final itemsTerlambat = items.where((item) => 
      item.status == PeminjamanItemStatus.dipinjam && 
      item.jatuhTempo.isBefore(now)
    ).length;

    return PeminjamanModel(
      id: json['id_peminjaman'] ?? json['id'],
      kodePeminjaman: json['kode_peminjaman'],
      peminjamId: json['peminjam_id'],
      peminjamNama: json['peminjam_nama'],
      peminjamEmail: json['peminjam_email'],
      status: _stringToStatus(json['status']),
      disetujuiOleh: json['disetujui_oleh'],
      disetujuiOlehNama: json['disetujui_oleh_nama'],
      disetujuiPada: json['disetujui_pada'] != null ? DateTime.parse(json['disetujui_pada']) : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
      deletedAt: json['deleted_at'] != null ? DateTime.parse(json['deleted_at']) : null,
      deletedBy: json['deleted_by'],
      version: json['version'] ?? 1,
      items: items,
      totalItems: totalItems,
      itemsDipinjam: itemsDipinjam,
      itemsDikembalikan: itemsDikembalikan,
      itemsTerlambat: itemsTerlambat,
    );
  }

  static PeminjamanStatus _stringToStatus(String status) {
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

  Map<String, dynamic> toJson() {
    return {
      'id_peminjaman': id,
      'kode_peminjaman': kodePeminjaman,
      'peminjam_id': peminjamId,
      'status': _statusToString(status),
      'disetujui_oleh': disetujuiOleh,
      'disetujui_pada': disetujuiPada?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (deletedAt != null) 'deleted_at': deletedAt!.toIso8601String(),
      if (deletedBy != null) 'deleted_by': deletedBy,
      'version': version,
    };
  }

  String _statusToString(PeminjamanStatus status) {
    switch (status) {
      case PeminjamanStatus.disetujui:
        return 'disetujui';
      case PeminjamanStatus.ditolak:
        return 'ditolak';
      case PeminjamanStatus.dibatalkan:
        return 'dibatalkan';
      case PeminjamanStatus.selesai:
        return 'selesai';
      default:
        return 'menunggu';
    }
  }
}

class PeminjamanItemModel extends PeminjamanItem {
  const PeminjamanItemModel({
    required String id,
    required String peminjamanId,
    required String alatId,
    String? alatKode,
    String? alatNama,
    String? subKategoriNama,
    String? kategoriNama,
    required DateTime jatuhTempo,
    required PeminjamanItemStatus status,
    required DateTime createdAt,
    DateTime? updatedAt,
    int perpanjanganKe = 0,
    DateTime? dikembalikanPada,
    String? kondisiKembali,
    int? denda,
  }) : super(
    id: id,
    peminjamanId: peminjamanId,
    alatId: alatId,
    alatKode: alatKode,
    alatNama: alatNama,
    subKategoriNama: subKategoriNama,
    kategoriNama: kategoriNama,
    jatuhTempo: jatuhTempo,
    status: status,
    createdAt: createdAt,
    updatedAt: updatedAt,
    perpanjanganKe: perpanjanganKe,
    dikembalikanPada: dikembalikanPada,
    kondisiKembali: kondisiKembali,
    denda: denda,
  );

  factory PeminjamanItemModel.fromJson(Map<String, dynamic> json) {
    return PeminjamanItemModel(
      id: json['id_peminjaman_item'] ?? json['id'],
      peminjamanId: json['peminjaman_id'],
      alatId: json['alat_id'],
      alatKode: json['alat_kode'],
      alatNama: json['alat_nama'],
      subKategoriNama: json['sub_kategori_nama'],
      kategoriNama: json['kategori_nama'],
      jatuhTempo: DateTime.parse(json['jatuh_tempo']),
      status: _stringToItemStatus(json['status']),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
      perpanjanganKe: json['perpanjangan_ke'] ?? 0,
      dikembalikanPada: json['dikembalikan_pada'] != null ? DateTime.parse(json['dikembalikan_pada']) : null,
      kondisiKembali: json['kondisi_kembali'],
      denda: json['denda'],
    );
  }

  static PeminjamanItemStatus _stringToItemStatus(String status) {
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

  Map<String, dynamic> toJson() {
    return {
      'id_peminjaman_item': id,
      'peminjaman_id': peminjamanId,
      'alat_id': alatId,
      'jatuh_tempo': jatuhTempo.toIso8601String(),
      'status': _itemStatusToString(status),
      'created_at': createdAt.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      'perpanjangan_ke': perpanjanganKe,
      if (dikembalikanPada != null) 'dikembalikan_pada': dikembalikanPada!.toIso8601String(),
      if (kondisiKembali != null) 'kondisi_kembali': kondisiKembali,
      if (denda != null) 'denda': denda,
    };
  }

  String _itemStatusToString(PeminjamanItemStatus status) {
    switch (status) {
      case PeminjamanItemStatus.dipinjam:
        return 'dipinjam';
      case PeminjamanItemStatus.dikembalikan:
        return 'dikembalikan';
      case PeminjamanItemStatus.dibatalkan:
        return 'dibatalkan';
      default:
        return 'menunggu';
    }
  }
}