import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/kategori.dart';
import '../../domain/entities/sub_kategori.dart';
import '../../domain/repositories/kategori_repository.dart';
import '../../domain/usecases/create_kategori.dart';
import '../../domain/usecases/create_sub_kategori.dart';
import '../../domain/usecases/delete_kategori.dart';
import '../../domain/usecases/delete_sub_kategori.dart';
import '../../domain/usecases/update_kategori.dart';
import '../../domain/usecases/update_sub_kategori.dart';
import 'kategori_event.dart';
import 'kategori_state.dart';

class KategoriBloc extends Bloc<KategoriEvent, KategoriState> {
  final KategoriRepository kategoriRepository;
  final CreateKategori createKategoriUseCase;
  final UpdateKategori updateKategoriUseCase;
  final DeleteKategori deleteKategoriUseCase;
  final CreateSubKategori createSubKategoriUseCase;
  final UpdateSubKategori updateSubKategoriUseCase;
  final DeleteSubKategori deleteSubKategoriUseCase;

  KategoriBloc({
    required this.kategoriRepository,
    required this.createKategoriUseCase,
    required this.updateKategoriUseCase,
    required this.deleteKategoriUseCase,
    required this.createSubKategoriUseCase,
    required this.updateSubKategoriUseCase,
    required this.deleteSubKategoriUseCase,
  }) : super(KategoriState.initial()) {
    on<LoadKategoriEvent>(_onLoadKategori);
    on<LoadKategoriByIdEvent>(_onLoadKategoriById);
    on<CreateKategoriEvent>(_onCreateKategori);
    on<UpdateKategoriEvent>(_onUpdateKategori);
    on<DeleteKategoriEvent>(_onDeleteKategori);

    on<LoadSubKategoriEvent>(_onLoadSubKategori);
    on<LoadSubKategoriByKategoriIdEvent>(_onLoadSubKategoriByKategoriId);
    on<CreateSubKategoriEvent>(_onCreateSubKategori);
    on<UpdateSubKategoriEvent>(_onUpdateSubKategori);
    on<DeleteSubKategoriEvent>(_onDeleteSubKategori);

    on<LoadCombinedDataEvent>(_onLoadCombinedData);
    on<ResetKategoriStateEvent>(_onResetState);
  }

  Future<void> _onLoadKategori(
    LoadKategoriEvent event,
    Emitter<KategoriState> emit,
  ) async {
    emit(state.copyWith(status: KategoriStatus.loading));

    try {
      final kategoriList = await kategoriRepository.getAllKategori();
      emit(
        state.copyWith(
          status: KategoriStatus.success,
          kategoriList: kategoriList,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: KategoriStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onLoadKategoriById(
    LoadKategoriByIdEvent event,
    Emitter<KategoriState> emit,
  ) async {
    emit(state.copyWith(status: KategoriStatus.loading));

    try {
      final kategori = await kategoriRepository.getKategoriById(event.id);
      emit(
        state.copyWith(
          status: KategoriStatus.success,
          selectedKategori: kategori,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: KategoriStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onCreateKategori(
    CreateKategoriEvent event,
    Emitter<KategoriState> emit,
  ) async {
    emit(state.copyWith(isCreatingKategori: true));

    try {
      final newKategori = await createKategoriUseCase.execute(event.kategori);
      final updatedList = [newKategori, ...state.kategoriList];

      emit(
        state.copyWith(
          kategoriList: updatedList,
          selectedKategori: newKategori,
          isCreatingKategori: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(errorMessage: e.toString(), isCreatingKategori: false),
      );
    }
  }

  Future<void> _onUpdateKategori(
    UpdateKategoriEvent event,
    Emitter<KategoriState> emit,
  ) async {
    emit(state.copyWith(isUpdatingKategori: true));

    try {
      final updatedKategori = await updateKategoriUseCase.execute(
        event.kategori,
      );
      final updatedList = state.kategoriList.map((kategori) {
        return kategori.id == updatedKategori.id ? updatedKategori : kategori;
      }).toList();

      emit(
        state.copyWith(
          kategoriList: updatedList,
          selectedKategori: updatedKategori,
          isUpdatingKategori: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(errorMessage: e.toString(), isUpdatingKategori: false),
      );
    }
  }

  Future<void> _onDeleteKategori(
    DeleteKategoriEvent event,
    Emitter<KategoriState> emit,
  ) async {
    emit(state.copyWith(isDeletingKategori: true));

    try {
      await deleteKategoriUseCase.execute(event.id);
      final updatedList = state.kategoriList
          .where((kategori) => kategori.id != event.id)
          .toList();

      // Also remove sub kategori terkait
      final updatedSubKategoriList = state.subKategoriList
          .where((sub) => sub.kategoriId != event.id)
          .toList();

      emit(
        state.copyWith(
          kategoriList: updatedList,
          subKategoriList: updatedSubKategoriList,
          isDeletingKategori: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(errorMessage: e.toString(), isDeletingKategori: false),
      );
    }
  }

  Future<void> _onLoadSubKategori(
    LoadSubKategoriEvent event,
    Emitter<KategoriState> emit,
  ) async {
    emit(state.copyWith(status: KategoriStatus.loading));

    try {
      final subKategoriList = await kategoriRepository.getAllSubKategori();
      emit(
        state.copyWith(
          status: KategoriStatus.success,
          subKategoriList: subKategoriList,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: KategoriStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onLoadSubKategoriByKategoriId(
    LoadSubKategoriByKategoriIdEvent event,
    Emitter<KategoriState> emit,
  ) async {
    emit(state.copyWith(status: KategoriStatus.loading));

    try {
      final subKategoriList = await kategoriRepository
          .getSubKategoriByKategoriId(event.kategoriId);
      emit(
        state.copyWith(
          status: KategoriStatus.success,
          subKategoriList: subKategoriList,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: KategoriStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onCreateSubKategori(
    CreateSubKategoriEvent event,
    Emitter<KategoriState> emit,
  ) async {
    emit(state.copyWith(isCreatingSubKategori: true));

    try {
      final newSubKategori = await createSubKategoriUseCase.execute(
        event.subKategori,
      );
      final updatedList = [newSubKategori, ...state.subKategoriList];

      // Update sub kategori count in kategori
      final updatedKategoriList = state.kategoriList.map((kategori) {
        if (kategori.id == newSubKategori.kategoriId) {
          return kategori.copyWith(
            subKategoriCount: kategori.subKategoriCount + 1,
          );
        }
        return kategori;
      }).toList();

      emit(
        state.copyWith(
          subKategoriList: updatedList,
          kategoriList: updatedKategoriList,
          selectedSubKategori: newSubKategori,
          isCreatingSubKategori: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          errorMessage: e.toString(),
          isCreatingSubKategori: false,
        ),
      );
    }
  }

  Future<void> _onUpdateSubKategori(
    UpdateSubKategoriEvent event,
    Emitter<KategoriState> emit,
  ) async {
    emit(state.copyWith(isUpdatingSubKategori: true));

    try {
      final updatedSubKategori = await updateSubKategoriUseCase.execute(
        event.subKategori,
      );
      final updatedList = state.subKategoriList.map((subKategori) {
        return subKategori.id == updatedSubKategori.id
            ? updatedSubKategori
            : subKategori;
      }).toList();

      emit(
        state.copyWith(
          subKategoriList: updatedList,
          selectedSubKategori: updatedSubKategori,
          isUpdatingSubKategori: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          errorMessage: e.toString(),
          isUpdatingSubKategori: false,
        ),
      );
    }
  }

  Future<void> _onDeleteSubKategori(
    DeleteSubKategoriEvent event,
    Emitter<KategoriState> emit,
  ) async {
    emit(state.copyWith(isDeletingSubKategori: true));

    try {
      final subKategoriToDelete = state.subKategoriList.firstWhere(
        (sub) => sub.id == event.id,
      );

      await deleteSubKategoriUseCase.execute(event.id);
      final updatedList = state.subKategoriList
          .where((sub) => sub.id != event.id)
          .toList();

      // Update sub kategori count in kategori
      final updatedKategoriList = state.kategoriList.map((kategori) {
        if (kategori.id == subKategoriToDelete.kategoriId) {
          return kategori.copyWith(
            subKategoriCount: kategori.subKategoriCount - 1,
          );
        }
        return kategori;
      }).toList();

      emit(
        state.copyWith(
          subKategoriList: updatedList,
          kategoriList: updatedKategoriList,
          isDeletingSubKategori: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          errorMessage: e.toString(),
          isDeletingSubKategori: false,
        ),
      );
    }
  }

  Future<void> _onLoadCombinedData(
    LoadCombinedDataEvent event,
    Emitter<KategoriState> emit,
  ) async {
    emit(state.copyWith(status: KategoriStatus.loading));

    try {
      final result = await kategoriRepository.getKategoriWithSubKategori();
      emit(
        state.copyWith(
          status: KategoriStatus.success,
          kategoriList: result['kategori'] as List<Kategori>,
          subKategoriList: result['subKategori'] as List<SubKategori>,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: KategoriStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onResetState(
    ResetKategoriStateEvent event,
    Emitter<KategoriState> emit,
  ) async {
    emit(KategoriState.initial());
  }
}
