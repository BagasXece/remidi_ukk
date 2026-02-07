import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:peminjaman_alat_app/features/alat/domain/usecases/create_alat.dart';
import 'package:peminjaman_alat_app/features/alat/domain/usecases/delete_alat.dart';
import 'package:peminjaman_alat_app/features/alat/domain/usecases/get_alat.dart';
import 'package:peminjaman_alat_app/features/alat/domain/usecases/get_alat_by_id.dart';
import 'package:peminjaman_alat_app/features/alat/domain/usecases/update_alat.dart';
import 'package:peminjaman_alat_app/features/alat/domain/usecases/upload_foto.dart';
import 'package:peminjaman_alat_app/features/alat/domain/usecases/create_bulk_alat.dart';
import 'alat_event.dart';
import 'alat_state.dart';

class AlatBloc extends Bloc<AlatEvent, AlatState> {
  final GetAlat getAlatUseCase;
  final GetAlatById getAlatByIdUseCase;
  final CreateAlat createAlatUseCase;
  final UpdateAlat updateAlatUseCase;
  final DeleteAlat deleteAlatUseCase;
  final UploadFoto uploadFotoUseCase;
  final CreateBulkAlat createBulkAlatUseCase;

  AlatBloc({
    required this.getAlatUseCase,
    required this.getAlatByIdUseCase,
    required this.createAlatUseCase,
    required this.updateAlatUseCase,
    required this.deleteAlatUseCase,
    required this.uploadFotoUseCase,
    required this.createBulkAlatUseCase,
  }) : super(AlatState.initial()) {
    on<LoadAlatEvent>(_onLoadAlat);
    on<LoadAlatByIdEvent>(_onLoadAlatById);
    on<CreateAlatEvent>(_onCreateAlat);
    on<CreateBulkAlatEvent>(_onCreateBulkAlat);
    on<UpdateAlatEvent>(_onUpdateAlat);
    on<DeleteAlatEvent>(_onDeleteAlat);
    on<UploadFotoEvent>(_onUploadFoto);
    on<ResetAlatStateEvent>(_onResetState);
  }

  Future<void> _onLoadAlat(LoadAlatEvent event, Emitter<AlatState> emit) async {
    emit(state.copyWith(status: AlatStatus.loading));

    try {
      final alatList = await getAlatUseCase.execute();
      emit(AlatState.success(alatList));
    } catch (e) {
      emit(AlatState.failure(e.toString()));
    }
  }

  Future<void> _onLoadAlatById(
    LoadAlatByIdEvent event,
    Emitter<AlatState> emit,
  ) async {
    emit(state.copyWith(status: AlatStatus.loading));

    try {
      final alat = await getAlatByIdUseCase.execute(event.id);
      emit(state.copyWith(status: AlatStatus.success, selectedAlat: alat));
    } catch (e) {
      emit(AlatState.failure(e.toString()));
    }
  }

  Future<void> _onCreateAlat(
    CreateAlatEvent event,
    Emitter<AlatState> emit,
  ) async {
    emit(state.copyWith(isCreating: true));

    try {
      final newAlat = await createAlatUseCase.execute(event.alat);
      final updatedList = [newAlat, ...state.alatList];

      emit(
        AlatState.success(
          updatedList,
        ).copyWith(selectedAlat: newAlat, isCreating: false),
      );

      // Trigger upload jika ada gambar
      if (event.imageBytes != null && event.fileName != null) {
        add(
          UploadFotoEvent(
            alatId: newAlat.id,
            imageBytes: event.imageBytes!,
            fileName: event.fileName!,
          ),
        );
      }
    } catch (e) {
      emit(AlatState.failure(e.toString()));
    }
  }

  Future<void> _onCreateBulkAlat(
    CreateBulkAlatEvent event,
    Emitter<AlatState> emit,
  ) async {
    emit(state.copyWith(isCreating: true));

    try {
      // Buat list alat identik
      final alats = List.generate(
        event.jumlah,
        (index) => event.alat.copyWith(id: ''), // Biarkan backend generate UUID
      );

      final newAlats = await createBulkAlatUseCase.execute(alats);
      final updatedList = [...newAlats, ...state.alatList];

      emit(AlatState.success(updatedList).copyWith(isCreating: false));

      // Trigger upload untuk alat pertama jika ada gambar
      // (Asumsi gambar sama untuk semua alat identik ini,
      // tapi dalam implementasi ini kita upload ke alat pertama saja untuk simplisitas
      // atau bisa upload satu per satu tapi itu berat.
      // Untuk alat identik biasanya gambarnya sama)

      if (event.imageBytes != null &&
          event.fileName != null &&
          newAlats.isNotEmpty) {
        add(
          UploadFotoEvent(
            alatId: newAlats[0].id,
            imageBytes: event.imageBytes!,
            fileName: event.fileName!,
          ),
        );

        // Catatan: Jika ingin semua alat punya foto, kita harus update semua model
        // setelah upload selesai. Ini bisa ditangani di _onUploadFoto later.
      }
    } catch (e) {
      emit(AlatState.failure(e.toString()));
    }
  }

  Future<void> _onUpdateAlat(
    UpdateAlatEvent event,
    Emitter<AlatState> emit,
  ) async {
    emit(state.copyWith(isUpdating: true));

    try {
      final updatedAlat = await updateAlatUseCase.execute(event.alat);
      final updatedList = state.alatList.map((alat) {
        return alat.id == updatedAlat.id ? updatedAlat : alat;
      }).toList();

      emit(
        AlatState.success(
          updatedList,
        ).copyWith(selectedAlat: updatedAlat, isUpdating: false),
      );

      // Trigger upload jika ada gambar baru
      if (event.imageBytes != null && event.fileName != null) {
        add(
          UploadFotoEvent(
            alatId: updatedAlat.id,
            imageBytes: event.imageBytes!,
            fileName: event.fileName!,
          ),
        );
      }
    } catch (e) {
      emit(AlatState.failure(e.toString()));
    }
  }

  Future<void> _onDeleteAlat(
    DeleteAlatEvent event,
    Emitter<AlatState> emit,
  ) async {
    emit(state.copyWith(isDeleting: true));

    try {
      await deleteAlatUseCase.execute(event.id);
      final updatedList = state.alatList
          .where((alat) => alat.id != event.id)
          .toList();

      emit(AlatState.success(updatedList).copyWith(isDeleting: false));
    } catch (e) {
      emit(AlatState.failure(e.toString()));
    }
  }

  Future<void> _onUploadFoto(
    UploadFotoEvent event,
    Emitter<AlatState> emit,
  ) async {
    emit(state.copyWith(isUploading: true));

    try {
      final fotoUrl = await uploadFotoUseCase.execute(
        event.imageBytes,
        event.fileName,
        event.alatId,
      );

      // Update alat dengan URL foto baru
      if (state.selectedAlat != null) {
        final updatedAlat = state.selectedAlat!.copyWith(fotoUrl: fotoUrl);
        await updateAlatUseCase.execute(updatedAlat);

        emit(state.copyWith(selectedAlat: updatedAlat, isUploading: false));
      }
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString(), isUploading: false));
    }
  }

  Future<void> _onResetState(
    ResetAlatStateEvent event,
    Emitter<AlatState> emit,
  ) async {
    emit(AlatState.initial());
  }
}
