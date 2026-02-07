import 'package:equatable/equatable.dart';

abstract class PengembalianEvent extends Equatable {
  const PengembalianEvent();

  @override
  List<Object> get props => [];
}

class LoadPeminjamanAktifEvent extends PengembalianEvent {
  const LoadPeminjamanAktifEvent();
}

class LoadPengembalianStatsEvent extends PengembalianEvent {
  const LoadPengembalianStatsEvent();
}

class HitungDendaEvent extends PengembalianEvent {
  final String peminjamanItemId;
  final String kondisiKembali;
  final DateTime waktuKembali;

  const HitungDendaEvent({
    required this.peminjamanItemId,
    required this.kondisiKembali,
    required this.waktuKembali,
  });

  @override
  List<Object> get props => [peminjamanItemId, kondisiKembali, waktuKembali];
}

class ProsesPengembalianEvent extends PengembalianEvent {
  final String peminjamanItemId;
  final String kondisiKembali;
  final String petugasId;
  final String catatan;

  const ProsesPengembalianEvent({
    required this.peminjamanItemId,
    required this.kondisiKembali,
    required this.petugasId,
    required this.catatan,
  });

  @override
  List<Object> get props => [
    peminjamanItemId,
    kondisiKembali,
    petugasId,
    catatan,
  ];
}

class RefreshPengembalianDataEvent extends PengembalianEvent {
  const RefreshPengembalianDataEvent();
}

class ResetDendaPreviewEvent extends PengembalianEvent {
  const ResetDendaPreviewEvent();
}

class UpdateStatusPeminjamanEvent extends PengembalianEvent {
  final String peminjamanId;

  const UpdateStatusPeminjamanEvent(this.peminjamanId);

  @override
  List<Object> get props => [peminjamanId];
}