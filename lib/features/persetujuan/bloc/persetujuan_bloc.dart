import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repositories/persetujuan_repository.dart';
import 'persetujuan_event.dart';
import 'persetujuan_state.dart';

class PersetujuanBloc extends Bloc<PersetujuanEvent, PersetujuanState> {
  final PersetujuanRepository repository;

  PersetujuanBloc({required this.repository}) 
      : super(PersetujuanState.initial()) {
    
    on<LoadPeminjamanMenungguEvent>(_onLoadPeminjamanMenunggu);
    on<LoadApprovalStatsEvent>(_onLoadApprovalStats);
    on<ApprovePeminjamanEvent>(_onApprovePeminjaman);
    on<RejectPeminjamanEvent>(_onRejectPeminjaman);
    on<CheckAlatAvailabilityEvent>(_onCheckAlatAvailability);
    on<RefreshPeminjamanListEvent>(_onRefreshPeminjamanList);
    on<ResetPersetujuanStateEvent>(_onResetState);
  }

  Future<void> _onLoadPeminjamanMenunggu(
    LoadPeminjamanMenungguEvent event,
    Emitter<PersetujuanState> emit,
  ) async {
    emit(state.copyWith(
      status: PersetujuanStatus.loading,
      isRefreshing: state.isRefreshing,
    ));

    try {
      final peminjamanMenunggu = await repository.getPeminjamanMenunggu();
      
      emit(state.copyWith(
        status: PersetujuanStatus.success,
        peminjamanMenunggu: peminjamanMenunggu,
        isRefreshing: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PersetujuanStatus.error,
        errorMessage: e.toString(),
        isRefreshing: false,
      ));
    }
  }

  Future<void> _onLoadApprovalStats(
    LoadApprovalStatsEvent event,
    Emitter<PersetujuanState> emit,
  ) async {
    try {
      final stats = await repository.getApprovalStats();
      emit(state.copyWith(stats: stats));
    } catch (e) {
      // Tidak fatal, biarkan stats tetap
      print('Failed to load stats: $e');
    }
  }

  Future<void> _onApprovePeminjaman(
    ApprovePeminjamanEvent event,
    Emitter<PersetujuanState> emit,
  ) async {
    emit(state.copyWith(
      status: PersetujuanStatus.approving,
      selectedPeminjamanId: event.peminjamanId,
    ));

    try {
      await repository.approvePeminjaman(
        peminjamanId: event.peminjamanId,
        petugasId: event.petugasId,
      );

      // Reload data setelah approve
      final peminjamanMenunggu = await repository.getPeminjamanMenunggu();
      final stats = await repository.getApprovalStats();

      emit(state.copyWith(
        status: PersetujuanStatus.approved,
        successMessage: 'Peminjaman berhasil disetujui',
        peminjamanMenunggu: peminjamanMenunggu,
        stats: stats,
        selectedPeminjamanId: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PersetujuanStatus.error,
        errorMessage: e.toString(),
        selectedPeminjamanId: null,
      ));
    }
  }

  Future<void> _onRejectPeminjaman(
    RejectPeminjamanEvent event,
    Emitter<PersetujuanState> emit,
  ) async {
    emit(state.copyWith(
      status: PersetujuanStatus.rejecting,
      selectedPeminjamanId: event.peminjamanId,
    ));

    try {
      await repository.rejectPeminjaman(
        peminjamanId: event.peminjamanId,
        petugasId: event.petugasId,
        alasan: event.alasan,
      );

      // Reload data setelah reject
      final peminjamanMenunggu = await repository.getPeminjamanMenunggu();
      final stats = await repository.getApprovalStats();

      emit(state.copyWith(
        status: PersetujuanStatus.rejected,
        successMessage: 'Peminjaman berhasil ditolak',
        peminjamanMenunggu: peminjamanMenunggu,
        stats: stats,
        selectedPeminjamanId: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PersetujuanStatus.error,
        errorMessage: e.toString(),
        selectedPeminjamanId: null,
      ));
    }
  }

  Future<void> _onCheckAlatAvailability(
    CheckAlatAvailabilityEvent event,
    Emitter<PersetujuanState> emit,
  ) async {
    emit(state.copyWith(status: PersetujuanStatus.checkingAvailability));

    try {
      final result = await repository.checkAlatAvailability(event.alatIds);
      emit(state.copyWith(
        availabilityCheck: result,
        status: PersetujuanStatus.success,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PersetujuanStatus.error,
        errorMessage: 'Gagal memeriksa ketersediaan alat',
      ));
    }
  }

  Future<void> _onRefreshPeminjamanList(
    RefreshPeminjamanListEvent event,
    Emitter<PersetujuanState> emit,
  ) async {
    emit(state.copyWith(isRefreshing: true));
    
    // Trigger reload
    add(const LoadPeminjamanMenungguEvent());
    add(const LoadApprovalStatsEvent());
  }

  void _onResetState(
    ResetPersetujuanStateEvent event,
    Emitter<PersetujuanState> emit,
  ) {
    emit(PersetujuanState.initial());
  }
}