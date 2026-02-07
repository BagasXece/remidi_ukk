import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/create_denda_tarif.dart';
import '../../domain/usecases/delete_denda_tarif.dart';
import '../../domain/usecases/get_denda_tarif.dart';
import '../../domain/usecases/update_denda_tarif.dart';
import 'denda_tarif_event.dart';
import 'denda_tarif_state.dart';

class DendaTarifBloc extends Bloc<DendaTarifEvent, DendaTarifState> {
  final GetDendaTarif getDendaTarif;
  final CreateDendaTarif createDendaTarif;
  final UpdateDendaTarif updateDendaTarif;
  final DeleteDendaTarif deleteDendaTarif;

  DendaTarifBloc({
    required this.getDendaTarif,
    required this.createDendaTarif,
    required this.updateDendaTarif,
    required this.deleteDendaTarif,
  }) : super(const DendaTarifState()) {
    on<LoadDendaTarifEvent>(_onLoadDendaTarif);
    on<CreateDendaTarifEvent>(_onCreateDendaTarif);
    on<UpdateDendaTarifEvent>(_onUpdateDendaTarif);
    on<DeleteDendaTarifEvent>(_onDeleteDendaTarif);
  }

  Future<void> _onLoadDendaTarif(
    LoadDendaTarifEvent event,
    Emitter<DendaTarifState> emit,
  ) async {
    emit(state.copyWith(status: DendaTarifStatus.loading));
    try {
      final list = await getDendaTarif();
      emit(
        state.copyWith(status: DendaTarifStatus.success, dendaTarifList: list),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: DendaTarifStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onCreateDendaTarif(
    CreateDendaTarifEvent event,
    Emitter<DendaTarifState> emit,
  ) async {
    emit(state.copyWith(isCreating: true));
    try {
      await createDendaTarif(event.dendaTarif);
      add(const LoadDendaTarifEvent());
      emit(state.copyWith(isCreating: false));
    } catch (e) {
      emit(state.copyWith(isCreating: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onUpdateDendaTarif(
    UpdateDendaTarifEvent event,
    Emitter<DendaTarifState> emit,
  ) async {
    emit(state.copyWith(isUpdating: true));
    try {
      await updateDendaTarif(event.dendaTarif);
      add(const LoadDendaTarifEvent());
      emit(state.copyWith(isUpdating: false));
    } catch (e) {
      emit(state.copyWith(isUpdating: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onDeleteDendaTarif(
    DeleteDendaTarifEvent event,
    Emitter<DendaTarifState> emit,
  ) async {
    emit(state.copyWith(isDeleting: true));
    try {
      await deleteDendaTarif(event.id);
      add(const LoadDendaTarifEvent());
      emit(state.copyWith(isDeleting: false));
    } catch (e) {
      emit(state.copyWith(isDeleting: false, errorMessage: e.toString()));
    }
  }
}
