import 'package:equatable/equatable.dart';
import 'package:peminjaman_alat_app/features/peminjaman/domain/entities/peminjaman_item.dart';
import 'peminjaman_status.dart';

class Peminjaman extends Equatable {
  final String id;
  final String kodePeminjaman;
  final String peminjamId;
  final String? peminjamNama;
  final String? peminjamEmail;
  final PeminjamanStatus status;
  final String? disetujuiOleh;
  final String? disetujuiOlehNama;
  final DateTime? disetujuiPada;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;
  final String? deletedBy;
  final int version;
  final List<PeminjamanItem> items;
  final int totalItems;
  final int itemsDipinjam;
  final int itemsDikembalikan;
  final int itemsTerlambat;

  const Peminjaman({
    required this.id,
    required this.kodePeminjaman,
    required this.peminjamId,
    this.peminjamNama,
    this.peminjamEmail,
    required this.status,
    this.disetujuiOleh,
    this.disetujuiOlehNama,
    this.disetujuiPada,
    required this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.deletedBy,
    required this.version,
    this.items = const [],
    this.totalItems = 0,
    this.itemsDipinjam = 0,
    this.itemsDikembalikan = 0,
    this.itemsTerlambat = 0,
  });

  factory Peminjaman.create({
    required String peminjamId,
  }) {
    return Peminjaman(
      id: '',
      kodePeminjaman: '',
      peminjamId: peminjamId,
      status: PeminjamanStatus.menunggu,
      createdAt: DateTime.now(),
      version: 1,
    );
  }

  bool get isDeleted => deletedAt != null;
  bool get isActive => status == PeminjamanStatus.disetujui;
  bool get isCompleted => status == PeminjamanStatus.selesai;
  bool get isWaiting => status == PeminjamanStatus.menunggu;
  bool get canAddItems => status == PeminjamanStatus.menunggu;
  bool get canRemoveItems => status == PeminjamanStatus.menunggu;
  bool get canUpdateStatus => !isCompleted && !isDeleted;
  
  double get progressPercentage {
    if (totalItems == 0) return 0;
    return (itemsDikembalikan / totalItems) * 100;
  }

  Peminjaman copyWith({
    String? id,
    String? kodePeminjaman,
    String? peminjamId,
    String? peminjamNama,
    String? peminjamEmail,
    PeminjamanStatus? status,
    String? disetujuiOleh,
    String? disetujuiOlehNama,
    DateTime? disetujuiPada,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    String? deletedBy,
    int? version,
    List<PeminjamanItem>? items,
    int? totalItems,
    int? itemsDipinjam,
    int? itemsDikembalikan,
    int? itemsTerlambat,
  }) {
    return Peminjaman(
      id: id ?? this.id,
      kodePeminjaman: kodePeminjaman ?? this.kodePeminjaman,
      peminjamId: peminjamId ?? this.peminjamId,
      peminjamNama: peminjamNama ?? this.peminjamNama,
      peminjamEmail: peminjamEmail ?? this.peminjamEmail,
      status: status ?? this.status,
      disetujuiOleh: disetujuiOleh ?? this.disetujuiOleh,
      disetujuiOlehNama: disetujuiOlehNama ?? this.disetujuiOlehNama,
      disetujuiPada: disetujuiPada ?? this.disetujuiPada,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      deletedBy: deletedBy ?? this.deletedBy,
      version: version ?? this.version,
      items: items ?? this.items,
      totalItems: totalItems ?? this.totalItems,
      itemsDipinjam: itemsDipinjam ?? this.itemsDipinjam,
      itemsDikembalikan: itemsDikembalikan ?? this.itemsDikembalikan,
      itemsTerlambat: itemsTerlambat ?? this.itemsTerlambat,
    );
  }

  @override
  List<Object?> get props => [
    id,
    kodePeminjaman,
    peminjamId,
    status,
    createdAt,
    version,
    totalItems,
  ];
}