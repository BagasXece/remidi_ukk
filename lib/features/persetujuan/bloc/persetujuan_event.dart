import 'package:equatable/equatable.dart';

abstract class PersetujuanEvent extends Equatable {
  const PersetujuanEvent();

  @override
  List<Object> get props => [];
}

class LoadPeminjamanMenungguEvent extends PersetujuanEvent {
  const LoadPeminjamanMenungguEvent();
}

class LoadApprovalStatsEvent extends PersetujuanEvent {
  const LoadApprovalStatsEvent();
}

class ApprovePeminjamanEvent extends PersetujuanEvent {
  final String peminjamanId;
  final String petugasId;

  const ApprovePeminjamanEvent({
    required this.peminjamanId,
    required this.petugasId,
  });

  @override
  List<Object> get props => [peminjamanId, petugasId];
}

class RejectPeminjamanEvent extends PersetujuanEvent {
  final String peminjamanId;
  final String petugasId;
  final String alasan;

  const RejectPeminjamanEvent({
    required this.peminjamanId,
    required this.petugasId,
    required this.alasan,
  });

  @override
  List<Object> get props => [peminjamanId, petugasId, alasan];
}

class CheckAlatAvailabilityEvent extends PersetujuanEvent {
  final List<String> alatIds;

  const CheckAlatAvailabilityEvent(this.alatIds);

  @override
  List<Object> get props => [alatIds];
}

class RefreshPeminjamanListEvent extends PersetujuanEvent {
  const RefreshPeminjamanListEvent();
}

class ResetPersetujuanStateEvent extends PersetujuanEvent {
  const ResetPersetujuanStateEvent();
}