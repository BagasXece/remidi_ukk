import 'package:equatable/equatable.dart';
import 'peminjaman_status.dart';

class PeminjamanItem extends Equatable {
  final String id;
  final String peminjamanId;
  final String alatId;
  final String? alatKode;
  final String? alatNama;
  final String? subKategoriNama;
  final String? kategoriNama;
  final DateTime jatuhTempo;
  final PeminjamanItemStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final int perpanjanganKe;
  final DateTime? dikembalikanPada;
  final String? kondisiKembali;
  final int? denda;

  const PeminjamanItem({
    required this.id,
    required this.peminjamanId,
    required this.alatId,
    this.alatKode,
    this.alatNama,
    this.subKategoriNama,
    this.kategoriNama,
    required this.jatuhTempo,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.perpanjanganKe = 0,
    this.dikembalikanPada,
    this.kondisiKembali,
    this.denda,
  });

  factory PeminjamanItem.create({
    required String peminjamanId,
    required String alatId,
    required DateTime jatuhTempo,
  }) {
    return PeminjamanItem(
      id: '',
      peminjamanId: peminjamanId,
      alatId: alatId,
      jatuhTempo: jatuhTempo,
      status: PeminjamanItemStatus.menunggu,
      createdAt: DateTime.now(),
      perpanjanganKe: 0,
    );
  }

  bool get isOverdue => jatuhTempo.isBefore(DateTime.now()) && 
                        status == PeminjamanItemStatus.dipinjam;
  bool get isReturned => status == PeminjamanItemStatus.dikembalikan;
  bool get isActive => status == PeminjamanItemStatus.dipinjam;
  int get overdueDays {
    if (!isOverdue) return 0;
    final now = DateTime.now();
    return now.difference(jatuhTempo).inDays;
  }

  PeminjamanItem copyWith({
    String? id,
    String? peminjamanId,
    String? alatId,
    String? alatKode,
    String? alatNama,
    String? subKategoriNama,
    String? kategoriNama,
    DateTime? jatuhTempo,
    PeminjamanItemStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? perpanjanganKe,
    DateTime? dikembalikanPada,
    String? kondisiKembali,
    int? denda,
  }) {
    return PeminjamanItem(
      id: id ?? this.id,
      peminjamanId: peminjamanId ?? this.peminjamanId,
      alatId: alatId ?? this.alatId,
      alatKode: alatKode ?? this.alatKode,
      alatNama: alatNama ?? this.alatNama,
      subKategoriNama: subKategoriNama ?? this.subKategoriNama,
      kategoriNama: kategoriNama ?? this.kategoriNama,
      jatuhTempo: jatuhTempo ?? this.jatuhTempo,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      perpanjanganKe: perpanjanganKe ?? this.perpanjanganKe,
      dikembalikanPada: dikembalikanPada ?? this.dikembalikanPada,
      kondisiKembali: kondisiKembali ?? this.kondisiKembali,
      denda: denda ?? this.denda,
    );
  }

  @override
  List<Object?> get props => [
    id,
    peminjamanId,
    alatId,
    jatuhTempo,
    status,
    createdAt,
  ];
}