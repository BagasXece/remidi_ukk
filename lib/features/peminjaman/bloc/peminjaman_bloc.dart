import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:peminjaman_alat_app/features/peminjaman/domain/entities/peminjaman.dart';
import 'package:peminjaman_alat_app/features/peminjaman/domain/entities/peminjaman_status.dart';
import 'package:peminjaman_alat_app/features/peminjaman/domain/repositories/peminjaman_repository.dart';
import 'peminjaman_event.dart';
import 'peminjaman_state.dart';
import 'package:peminjaman_alat_app/models/user_model.dart';

class PeminjamanBloc extends Bloc<PeminjamanEvent, PeminjamanState> {
  final PeminjamanRepository peminjamanRepository;

  PeminjamanBloc({required this.peminjamanRepository})
    : super(PeminjamanState.initial()) {
    on<LoadPeminjamanEvent>(_onLoadPeminjaman);
    on<LoadPeminjamanByIdEvent>(_onLoadPeminjamanById);
    on<CreatePeminjamanEvent>(_onCreatePeminjaman);
    on<UpdatePeminjamanEvent>(_onUpdatePeminjaman);
    on<DeletePeminjamanEvent>(_onDeletePeminjaman);
    on<AddPeminjamanItemEvent>(_onAddPeminjamanItem);
    on<RemovePeminjamanItemEvent>(_onRemovePeminjamanItem);
    on<UpdatePeminjamanStatusEvent>(_onUpdatePeminjamanStatus);
    on<UpdateItemStatusEvent>(_onUpdateItemStatus);
    on<SearchUsersEvent>(_onSearchUsers);
    on<SearchAvailableAlatEvent>(_onSearchAvailableAlat);
    on<LoadPeminjamanStatsEvent>(_onLoadPeminjamanStats);
    on<ResetPeminjamanStateEvent>(_onResetState);
    on<SelectPeminjamanEvent>(_onSelectPeminjaman);
  }

  Future<void> _onLoadPeminjaman(
    LoadPeminjamanEvent event,
    Emitter<PeminjamanState> emit,
  ) async {
    emit(state.copyWith(status: PeminjamanStatusState.loading));

    try {
      final peminjamanList = await peminjamanRepository.getAllPeminjaman();

      // Apply filtering
      var filteredList = peminjamanList;

      if (event.filterStatus != null && event.filterStatus!.isNotEmpty) {
        filteredList = filteredList.where((p) {
          if (event.filterStatus == 'semua') return true;
          return p.status.name == event.filterStatus;
        }).toList();
      }

      if (event.userId != null) {
        filteredList = filteredList.where((p) {
          return p.peminjamId == event.userId;
        }).toList();
      }

      if (event.searchQuery != null && event.searchQuery!.isNotEmpty) {
        final query = event.searchQuery!.toLowerCase();
        filteredList = filteredList.where((p) {
          return p.kodePeminjaman.toLowerCase().contains(query) ||
              (p.peminjamNama?.toLowerCase().contains(query) ?? false) ||
              (p.peminjamEmail?.toLowerCase().contains(query) ?? false);
        }).toList();
      }

      emit(
        state.copyWith(
          status: PeminjamanStatusState.success,
          peminjamanList: peminjamanList,
          filteredPeminjamanList: filteredList,
          filterStatus: event.filterStatus,
          searchQuery: event.searchQuery,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: PeminjamanStatusState.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onLoadPeminjamanById(
    LoadPeminjamanByIdEvent event,
    Emitter<PeminjamanState> emit,
  ) async {
    emit(state.copyWith(status: PeminjamanStatusState.loading));

    try {
      final peminjaman = await peminjamanRepository.getPeminjamanById(event.id);
      emit(
        state.copyWith(
          status: PeminjamanStatusState.success,
          selectedPeminjaman: peminjaman,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: PeminjamanStatusState.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onCreatePeminjaman(
    CreatePeminjamanEvent event,
    Emitter<PeminjamanState> emit,
  ) async {
    emit(state.copyWith(isCreating: true));

    try {
      // Check availability first
      for (final item in event.items) {
        final isAvailable = await peminjamanRepository.checkAlatAvailability(
          item.alatId,
        );
        if (!isAvailable) {
          throw Exception('Alat dengan ID ${item.alatId} tidak tersedia');
        }
      }

      final newPeminjaman = Peminjaman.create(peminjamId: event.peminjamId);
      final createdPeminjaman = await peminjamanRepository.createPeminjaman(
        newPeminjaman,
      );

      // Save items
      for (final item in event.items) {
        await peminjamanRepository.addPeminjamanItem(
          peminjamanId: createdPeminjaman.id,
          alatId: item.alatId,
          jatuhTempo: item.jatuhTempo,
        );
      }

      // Refresh data to get full object with items
      final finalPeminjaman = await peminjamanRepository.getPeminjamanById(
        createdPeminjaman.id,
      );

      final updatedList = [finalPeminjaman, ...state.peminjamanList];
      final updatedFilteredList = [
        finalPeminjaman,
        ...state.filteredPeminjamanList,
      ];

      emit(
        state.copyWith(
          peminjamanList: updatedList,
          filteredPeminjamanList: updatedFilteredList,
          selectedPeminjaman: finalPeminjaman,
          showForm: false, // Hide form on success
          isCreating: false,
        ),
      );
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString(), isCreating: false));
    }
  }

  Future<void> _onUpdatePeminjaman(
    UpdatePeminjamanEvent event,
    Emitter<PeminjamanState> emit,
  ) async {
    emit(state.copyWith(isUpdating: true));

    try {
      final updatedPeminjaman = await peminjamanRepository.updatePeminjaman(
        event.peminjaman,
      );

      // Sync items for "menunggu" status
      if (updatedPeminjaman.status == PeminjamanStatus.menunggu) {
        final currentItems = await peminjamanRepository
            .getPeminjamanById(updatedPeminjaman.id)
            .then((p) => p.items);
        final newItemIds = event.peminjaman.items.map((i) => i.id).toSet();

        // Items to remove (exist in DB but not in event)
        for (final currentItem in currentItems) {
          if (!newItemIds.contains(currentItem.id)) {
            await peminjamanRepository.removePeminjamanItem(currentItem.id);
          }
        }

        // Items to add (new items in event usually have empty/temp ID)
        for (final newItem in event.peminjaman.items) {
          if (newItem.id.isEmpty || newItem.id.startsWith('temp_')) {
            await peminjamanRepository.addPeminjamanItem(
              peminjamanId: updatedPeminjaman.id,
              alatId: newItem.alatId,
              jatuhTempo: newItem.jatuhTempo,
            );
          }
        }
      }

      // Reload to get final state
      final finalPeminjaman = await peminjamanRepository.getPeminjamanById(
        updatedPeminjaman.id,
      );

      final updatedList = state.peminjamanList.map((p) {
        return p.id == finalPeminjaman.id ? finalPeminjaman : p;
      }).toList();

      final updatedFilteredList = state.filteredPeminjamanList.map((p) {
        return p.id == finalPeminjaman.id ? finalPeminjaman : p;
      }).toList();

      emit(
        state.copyWith(
          peminjamanList: updatedList,
          filteredPeminjamanList: updatedFilteredList,
          selectedPeminjaman: finalPeminjaman,
          showForm: false, // Hide form on success
          isUpdating: false,
        ),
      );
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString(), isUpdating: false));
    }
  }

  Future<void> _onDeletePeminjaman(
    DeletePeminjamanEvent event,
    Emitter<PeminjamanState> emit,
  ) async {
    emit(state.copyWith(isDeleting: true));

    try {
      await peminjamanRepository.deletePeminjaman(event.id);

      final updatedList = state.peminjamanList
          .where((p) => p.id != event.id)
          .toList();

      final updatedFilteredList = state.filteredPeminjamanList
          .where((p) => p.id != event.id)
          .toList();

      emit(
        state.copyWith(
          peminjamanList: updatedList,
          filteredPeminjamanList: updatedFilteredList,
          selectedPeminjaman: null,
          isDeleting: false,
        ),
      );
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString(), isDeleting: false));
    }
  }

  Future<void> _onAddPeminjamanItem(
    AddPeminjamanItemEvent event,
    Emitter<PeminjamanState> emit,
  ) async {
    emit(state.copyWith(isAddingItem: true));

    try {
      // Check availability first
      final isAvailable = await peminjamanRepository.checkAlatAvailability(
        event.alatId,
      );
      if (!isAvailable) {
        throw Exception('Alat tidak tersedia');
      }

      final newItem = await peminjamanRepository.addPeminjamanItem(
        peminjamanId: event.peminjamanId,
        alatId: event.alatId,
        jatuhTempo: event.jatuhTempo,
      );

      if (state.selectedPeminjaman != null) {
        final updatedPeminjaman = state.selectedPeminjaman!.copyWith(
          items: [...state.selectedPeminjaman!.items, newItem],
          totalItems: state.selectedPeminjaman!.totalItems + 1,
        );

        emit(
          state.copyWith(
            selectedPeminjaman: updatedPeminjaman,
            isAddingItem: false,
          ),
        );
      }
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString(), isAddingItem: false));
    }
  }

  Future<void> _onRemovePeminjamanItem(
    RemovePeminjamanItemEvent event,
    Emitter<PeminjamanState> emit,
  ) async {
    emit(state.copyWith(isRemovingItem: true));

    try {
      await peminjamanRepository.removePeminjamanItem(event.itemId);

      if (state.selectedPeminjaman != null) {
        final updatedItems = state.selectedPeminjaman!.items
            .where((item) => item.id != event.itemId)
            .toList();

        final updatedPeminjaman = state.selectedPeminjaman!.copyWith(
          items: updatedItems,
          totalItems: state.selectedPeminjaman!.totalItems - 1,
        );

        emit(
          state.copyWith(
            selectedPeminjaman: updatedPeminjaman,
            isRemovingItem: false,
          ),
        );
      }
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString(), isRemovingItem: false));
    }
  }

  Future<void> _onUpdatePeminjamanStatus(
    UpdatePeminjamanStatusEvent event,
    Emitter<PeminjamanState> emit,
  ) async {
    emit(state.copyWith(isUpdatingStatus: true));

    try {
      final updatedPeminjaman = await peminjamanRepository
          .updatePeminjamanStatus(
            event.peminjamanId,
            event.newStatus,
            event.userId,
          );

      // Update in lists
      final updatedList = state.peminjamanList.map((p) {
        return p.id == updatedPeminjaman.id ? updatedPeminjaman : p;
      }).toList();

      final updatedFilteredList = state.filteredPeminjamanList.map((p) {
        return p.id == updatedPeminjaman.id ? updatedPeminjaman : p;
      }).toList();

      emit(
        state.copyWith(
          peminjamanList: updatedList,
          filteredPeminjamanList: updatedFilteredList,
          selectedPeminjaman: updatedPeminjaman,
          isUpdatingStatus: false,
        ),
      );
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString(), isUpdatingStatus: false));
    }
  }

  Future<void> _onUpdateItemStatus(
    UpdateItemStatusEvent event,
    Emitter<PeminjamanState> emit,
  ) async {
    try {
      final updatedItem = await peminjamanRepository.updateItemStatus(
        event.itemId,
        event.newStatus,
      );

      if (state.selectedPeminjaman != null) {
        final updatedItems = state.selectedPeminjaman!.items.map((item) {
          return item.id == updatedItem.id ? updatedItem : item;
        }).toList();

        final updatedPeminjaman = state.selectedPeminjaman!.copyWith(
          items: updatedItems,
        );

        emit(state.copyWith(selectedPeminjaman: updatedPeminjaman));
      }
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onSearchUsers(
    SearchUsersEvent event,
    Emitter<PeminjamanState> emit,
  ) async {
    try {
      final results = await peminjamanRepository.searchUsers(event.query);
      emit(state.copyWith(userSearchResults: results));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onSearchAvailableAlat(
    SearchAvailableAlatEvent event,
    Emitter<PeminjamanState> emit,
  ) async {
    try {
      final results = await peminjamanRepository.searchAvailableAlat(
        event.query,
      );
      emit(state.copyWith(alatSearchResults: results));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onLoadPeminjamanStats(
    LoadPeminjamanStatsEvent event,
    Emitter<PeminjamanState> emit,
  ) async {
    try {
      final stats = await peminjamanRepository.getPeminjamanStats();
      emit(state.copyWith(stats: stats));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  void _onResetState(
    ResetPeminjamanStateEvent event,
    Emitter<PeminjamanState> emit,
  ) {
    emit(PeminjamanState.initial());
  }

  void _onSelectPeminjaman(
    SelectPeminjamanEvent event,
    Emitter<PeminjamanState> emit,
  ) {
    emit(
      state.copyWith(
        selectedPeminjaman: event.peminjaman,
        showForm: event.peminjaman != null,
      ),
    );
  }
}
