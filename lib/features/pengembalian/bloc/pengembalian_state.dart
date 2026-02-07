import 'package:equatable/equatable.dart';
import '../data/models/pengembalian_model.dart';
import '../data/models/denda_model.dart';

enum PengembalianStatus {
  initial,
  loading,
  success,
  error,
  calculating,
  calculated,
  processing,
  processed,
  refreshing,
}

class PengembalianState extends Equatable {
  final PengembalianStatus status;
  final List<PeminjamanAktif> peminjamanAktif;
  final DendaDetail? dendaPreview;
  final PengembalianResult? pengembalianResult;
  final Map<String, dynamic> stats;
  final String? errorMessage;
  final String? successMessage;
  final bool isRefreshing;
  final String? selectedItemId;

  const PengembalianState({
    this.status = PengembalianStatus.initial,
    this.peminjamanAktif = const [],
    this.dendaPreview,
    this.pengembalianResult,
    this.stats = const {},
    this.errorMessage,
    this.successMessage,
    this.isRefreshing = false,
    this.selectedItemId,
  });

  factory PengembalianState.initial() {
    return const PengembalianState(
      status: PengembalianStatus.initial,
    );
  }

  factory PengembalianState.loading({bool refreshing = false}) {
    return PengembalianState(
      status: PengembalianStatus.loading,
      isRefreshing: refreshing,
    );
  }

  factory PengembalianState.success({
    List<PeminjamanAktif>? peminjamanAktif,
    Map<String, dynamic>? stats,
  }) {
    return PengembalianState(
      status: PengembalianStatus.success,
      peminjamanAktif: peminjamanAktif ?? const [],
      stats: stats ?? const {},
    );
  }

  factory PengembalianState.error(String errorMessage) {
    return PengembalianState(
      status: PengembalianStatus.error,
      errorMessage: errorMessage,
    );
  }

  factory PengembalianState.calculating(String itemId) {
    return PengembalianState(
      status: PengembalianStatus.calculating,
      selectedItemId: itemId,
    );
  }

  factory PengembalianState.calculated(DendaDetail dendaPreview) {
    return PengembalianState(
      status: PengembalianStatus.calculated,
      dendaPreview: dendaPreview,
    );
  }

  factory PengembalianState.processing(String itemId) {
    return PengembalianState(
      status: PengembalianStatus.processing,
      selectedItemId: itemId,
    );
  }

  factory PengembalianState.processed(PengembalianResult result) {
    return PengembalianState(
      status: PengembalianStatus.processed,
      pengembalianResult: result,
      successMessage: result.message,
    );
  }

  bool get isLoading => status == PengembalianStatus.loading;
  bool get isCalculating => status == PengembalianStatus.calculating;
  bool get isProcessing => status == PengembalianStatus.processing;
  bool get hasDendaPreview => dendaPreview != null;
  bool get hasError => errorMessage != null;
  bool get hasSuccess => successMessage != null;

  @override
  List<Object?> get props => [
    status,
    peminjamanAktif,
    dendaPreview,
    pengembalianResult,
    stats,
    errorMessage,
    successMessage,
    isRefreshing,
    selectedItemId,
  ];

  PengembalianState copyWith({
    PengembalianStatus? status,
    List<PeminjamanAktif>? peminjamanAktif,
    DendaDetail? dendaPreview,
    PengembalianResult? pengembalianResult,
    Map<String, dynamic>? stats,
    String? errorMessage,
    String? successMessage,
    bool? isRefreshing,
    String? selectedItemId,
  }) {
    return PengembalianState(
      status: status ?? this.status,
      peminjamanAktif: peminjamanAktif ?? this.peminjamanAktif,
      dendaPreview: dendaPreview ?? this.dendaPreview,
      pengembalianResult: pengembalianResult ?? this.pengembalianResult,
      stats: stats ?? this.stats,
      errorMessage: errorMessage ?? this.errorMessage,
      successMessage: successMessage ?? this.successMessage,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      selectedItemId: selectedItemId ?? this.selectedItemId,
    );
  }
}