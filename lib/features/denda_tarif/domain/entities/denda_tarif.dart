import 'package:equatable/equatable.dart';

/// Entity representing a fine rate configuration
class DendaTarif extends Equatable {
  final String id;
  final String subKategoriId;
  final String? subKategoriNama;
  final String? kategoriNama;
  final JenisDenda jenisDenda;
  final int tarif;
  final String? keterangan;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;
  final String? createdBy;
  final String? updatedBy;
  final String? deletedBy;

  const DendaTarif({
    required this.id,
    required this.subKategoriId,
    this.subKategoriNama,
    this.kategoriNama,
    required this.jenisDenda,
    required this.tarif,
    this.keterangan,
    required this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.createdBy,
    this.updatedBy,
    this.deletedBy,
  });

  bool get isDeleted => deletedAt != null;

  String get jenisDendaText {
    switch (jenisDenda) {
      case JenisDenda.keterlambatan:
        return 'Keterlambatan';
      case JenisDenda.kerusakan:
        return 'Kerusakan';
      case JenisDenda.kehilangan:
        return 'Kehilangan';
    }
  }

  String get tarifFormatted {
    return 'Rp ${tarif.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }

  DendaTarif copyWith({
    String? id,
    String? subKategoriId,
    String? subKategoriNama,
    String? kategoriNama,
    JenisDenda? jenisDenda,
    int? tarif,
    String? keterangan,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    String? createdBy,
    String? updatedBy,
    String? deletedBy,
  }) {
    return DendaTarif(
      id: id ?? this.id,
      subKategoriId: subKategoriId ?? this.subKategoriId,
      subKategoriNama: subKategoriNama ?? this.subKategoriNama,
      kategoriNama: kategoriNama ?? this.kategoriNama,
      jenisDenda: jenisDenda ?? this.jenisDenda,
      tarif: tarif ?? this.tarif,
      keterangan: keterangan ?? this.keterangan,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
      deletedBy: deletedBy ?? this.deletedBy,
    );
  }

  @override
  List<Object?> get props => [id, subKategoriId, jenisDenda, tarif, createdAt];
}

/// Enum for types of fines
enum JenisDenda { keterlambatan, kerusakan, kehilangan }

extension JenisDendaExtension on JenisDenda {
  String get displayName {
    switch (this) {
      case JenisDenda.keterlambatan:
        return 'Keterlambatan';
      case JenisDenda.kerusakan:
        return 'Kerusakan';
      case JenisDenda.kehilangan:
        return 'Kehilangan';
    }
  }

  String get value {
    switch (this) {
      case JenisDenda.keterlambatan:
        return 'keterlambatan';
      case JenisDenda.kerusakan:
        return 'kerusakan';
      case JenisDenda.kehilangan:
        return 'kehilangan';
    }
  }

  static JenisDenda fromString(String value) {
    switch (value.toLowerCase()) {
      case 'keterlambatan':
        return JenisDenda.keterlambatan;
      case 'kerusakan':
        return JenisDenda.kerusakan;
      case 'kehilangan':
        return JenisDenda.kehilangan;
      default:
        return JenisDenda.keterlambatan;
    }
  }
}
