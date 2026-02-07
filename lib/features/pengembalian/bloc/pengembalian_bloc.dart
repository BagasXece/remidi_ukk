import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repositories/pengembalian_repository.dart';
import 'pengembalian_event.dart';
import 'pengembalian_state.dart';

class PengembalianBloc extends Bloc<PengembalianEvent, PengembalianState> {
  final PengembalianRepository repository;

  PengembalianBloc({required this.repository}) 
      : super(PengembalianState.initial()) {
    
    on<LoadPeminjamanAktifEvent>(_onLoadPeminjamanAktif);
    on<LoadPengembalianStatsEvent>(_onLoadPengembalianStats);
    on<HitungDendaEvent>(_onHitungDenda);
    on<ProsesPengembalianEvent>(_onProsesPengembalian);
    on<RefreshPengembalianDataEvent>(_onRefreshData);
    on<ResetDendaPreviewEvent>(_onResetDendaPreview);
    on<UpdateStatusPeminjamanEvent>(_onUpdateStatusPeminjaman);
  }

  Future<void> _onLoadPeminjamanAktif(
    LoadPeminjamanAktifEvent event,
    Emitter<PengembalianState> emit,
  ) async {
    emit(state.copyWith(
      status: PengembalianStatus.loading,
      isRefreshing: state.isRefreshing,
    ));

    try {
      final peminjamanAktif = await repository.getPeminjamanAktif();
      
      emit(state.copyWith(
        status: PengembalianStatus.success,
        peminjamanAktif: peminjamanAktif,
        isRefreshing: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PengembalianStatus.error,
        errorMessage: e.toString(),
        isRefreshing: false,
      ));
    }
  }

  Future<void> _onLoadPengembalianStats(
    LoadPengembalianStatsEvent event,
    Emitter<PengembalianState> emit,
  ) async {
    try {
      final stats = await repository.getPengembalianStats();
      emit(state.copyWith(stats: stats));
    } catch (e) {
      // Tidak fatal, biarkan stats tetap
      print('Failed to load stats: $e');
    }
  }

  Future<void> _onHitungDenda(
    HitungDendaEvent event,
    Emitter<PengembalianState> emit,
  ) async {
    emit(state.copyWith(
      status: PengembalianStatus.calculating,
      selectedItemId: event.peminjamanItemId,
    ));

    try {
      final dendaPreview = await repository.hitungDenda(
        peminjamanItemId: event.peminjamanItemId,
        kondisiKembali: event.kondisiKembali,
        waktuKembali: event.waktuKembali,
      );

      emit(state.copyWith(
        status: PengembalianStatus.calculated,
        dendaPreview: dendaPreview,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PengembalianStatus.error,
        errorMessage: e.toString(),
        selectedItemId: null,
      ));
    }
  }

  Future<void> _onProsesPengembalian(
    ProsesPengembalianEvent event,
    Emitter<PengembalianState> emit,
  ) async {
    emit(state.copyWith(
      status: PengembalianStatus.processing,
      selectedItemId: event.peminjamanItemId,
    ));

    try {
      final result = await repository.prosesPengembalian(
        peminjamanItemId: event.peminjamanItemId,
        kondisiKembali: event.kondisiKembali,
        petugasId: event.petugasId,
        catatan: event.catatan,
      );

      if (result.success) {
        // Reload data setelah pengembalian berhasil
        final peminjamanAktif = await repository.getPeminjamanAktif();
        final stats = await repository.getPengembalianStats();

        emit(state.copyWith(
          status: PengembalianStatus.processed,
          pengembalianResult: result,
          peminjamanAktif: peminjamanAktif,
          stats: stats,
          dendaPreview: null,
          selectedItemId: null,
        ));
      } else {
        emit(state.copyWith(
          status: PengembalianStatus.error,
          errorMessage: result.error,
          selectedItemId: null,
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: PengembalianStatus.error,
        errorMessage: e.toString(),
        selectedItemId: null,
      ));
    }
  }

  Future<void> _onRefreshData(
    RefreshPengembalianDataEvent event,
    Emitter<PengembalianState> emit,
  ) async {
    emit(state.copyWith(isRefreshing: true));
    
    // Trigger reload
    add(const LoadPeminjamanAktifEvent());
    add(const LoadPengembalianStatsEvent());
  }

  void _onResetDendaPreview(
    ResetDendaPreviewEvent event,
    Emitter<PengembalianState> emit,
  ) {
    emit(state.copyWith(
      dendaPreview: null,
      status: PengembalianStatus.success,
    ));
  }

  Future<void> _onUpdateStatusPeminjaman(
    UpdateStatusPeminjamanEvent event,
    Emitter<PengembalianState> emit,
  ) async {
    try {
      await repository.updateStatusPeminjaman(event.peminjamanId);
    } catch (e) {
      print('Failed to update peminjaman status: $e');
    }
  }
}