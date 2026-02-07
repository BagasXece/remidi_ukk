import 'package:equatable/equatable.dart';
import '../data/models/persetujuan_model.dart';

enum PersetujuanStatus {
  initial,
  loading,
  success,
  error,
  approving,
  approved,
  rejecting,
  rejected,
  checkingAvailability,
}

class PersetujuanState extends Equatable {
  final PersetujuanStatus status;
  final List<PeminjamanDetail> peminjamanMenunggu;
  final ApprovalStats stats;
  final String? errorMessage;
  final String? successMessage;
  final bool isRefreshing;
  final Map<String, dynamic>? availabilityCheck;
  final String? selectedPeminjamanId;

  const PersetujuanState({
    this.status = PersetujuanStatus.initial,
    this.peminjamanMenunggu = const [],
    this.stats = const ApprovalStats(
      totalMenunggu: 0,
      totalDisetujui: 0,
      totalDitolak: 0,
      totalSelesai: 0,
    ),
    this.errorMessage,
    this.successMessage,
    this.isRefreshing = false,
    this.availabilityCheck,
    this.selectedPeminjamanId,
  });

  factory PersetujuanState.initial() {
    return const PersetujuanState(
      status: PersetujuanStatus.initial,
    );
  }

  factory PersetujuanState.loading({bool refreshing = false}) {
    return PersetujuanState(
      status: PersetujuanStatus.loading,
      isRefreshing: refreshing,
    );
  }

  factory PersetujuanState.success({
    List<PeminjamanDetail>? peminjamanMenunggu,
    ApprovalStats? stats,
  }) {
    return PersetujuanState(
      status: PersetujuanStatus.success,
      peminjamanMenunggu: peminjamanMenunggu ?? const [],
      stats: stats ?? const ApprovalStats(
        totalMenunggu: 0,
        totalDisetujui: 0,
        totalDitolak: 0,
        totalSelesai: 0,
      ),
    );
  }

  factory PersetujuanState.error(String errorMessage) {
    return PersetujuanState(
      status: PersetujuanStatus.error,
      errorMessage: errorMessage,
    );
  }

  factory PersetujuanState.approving(String peminjamanId) {
    return PersetujuanState(
      status: PersetujuanStatus.approving,
      selectedPeminjamanId: peminjamanId,
    );
  }

  factory PersetujuanState.approved(String successMessage) {
    return PersetujuanState(
      status: PersetujuanStatus.approved,
      successMessage: successMessage,
    );
  }

  factory PersetujuanState.rejecting(String peminjamanId) {
    return PersetujuanState(
      status: PersetujuanStatus.rejecting,
      selectedPeminjamanId: peminjamanId,
    );
  }

  factory PersetujuanState.rejected(String successMessage) {
    return PersetujuanState(
      status: PersetujuanStatus.rejected,
      successMessage: successMessage,
    );
  }

  factory PersetujuanState.checkingAvailability() {
    return const PersetujuanState(
      status: PersetujuanStatus.checkingAvailability,
    );
  }

  bool get isLoading => status == PersetujuanStatus.loading;
  bool get isApproving => status == PersetujuanStatus.approving;
  bool get isRejecting => status == PersetujuanStatus.rejecting;
  bool get isCheckingAvailability => 
      status == PersetujuanStatus.checkingAvailability;
  
  bool get hasError => errorMessage != null;
  bool get hasSuccess => successMessage != null;

  @override
  List<Object?> get props => [
    status,
    peminjamanMenunggu,
    stats,
    errorMessage,
    successMessage,
    isRefreshing,
    availabilityCheck,
    selectedPeminjamanId,
  ];

  PersetujuanState copyWith({
    PersetujuanStatus? status,
    List<PeminjamanDetail>? peminjamanMenunggu,
    ApprovalStats? stats,
    String? errorMessage,
    String? successMessage,
    bool? isRefreshing,
    Map<String, dynamic>? availabilityCheck,
    String? selectedPeminjamanId,
  }) {
    return PersetujuanState(
      status: status ?? this.status,
      peminjamanMenunggu: peminjamanMenunggu ?? this.peminjamanMenunggu,
      stats: stats ?? this.stats,
      errorMessage: errorMessage ?? this.errorMessage,
      successMessage: successMessage ?? this.successMessage,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      availabilityCheck: availabilityCheck ?? this.availabilityCheck,
      selectedPeminjamanId: selectedPeminjamanId ?? this.selectedPeminjamanId,
    );
  }
}