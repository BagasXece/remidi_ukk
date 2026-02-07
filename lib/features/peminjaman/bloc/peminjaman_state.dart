import 'package:equatable/equatable.dart';
import 'package:peminjaman_alat_app/features/peminjaman/domain/entities/peminjaman.dart';
import 'package:peminjaman_alat_app/models/user_model.dart';

enum PeminjamanStatusState { initial, loading, success, failure }

class PeminjamanState extends Equatable {
  final PeminjamanStatusState status;
  final List<Peminjaman> peminjamanList;
  final Peminjaman? selectedPeminjaman;
  final List<Peminjaman> filteredPeminjamanList;
  final String? errorMessage;
  final bool isCreating;
  final bool isUpdating;
  final bool isDeleting;
  final bool isAddingItem;
  final bool isRemovingItem;
  final bool isUpdatingStatus;
  final String? filterStatus;
  final String? searchQuery;
  final Map<String, dynamic>? stats;
  final List<AppUser>? userSearchResults;
  final List<dynamic>? alatSearchResults;
  final bool showForm;

  const PeminjamanState({
    this.status = PeminjamanStatusState.initial,
    this.peminjamanList = const [],
    this.selectedPeminjaman,
    this.filteredPeminjamanList = const [],
    this.errorMessage,
    this.isCreating = false,
    this.isUpdating = false,
    this.isDeleting = false,
    this.isAddingItem = false,
    this.isRemovingItem = false,
    this.isUpdatingStatus = false,
    this.filterStatus,
    this.searchQuery,
    this.stats,
    this.userSearchResults,
    this.alatSearchResults,
    this.showForm = false,
  });

  factory PeminjamanState.initial() {
    return const PeminjamanState(
      status: PeminjamanStatusState.initial,
      peminjamanList: [],
      filteredPeminjamanList: [],
      showForm: false,
    );
  }

  factory PeminjamanState.loading() {
    return const PeminjamanState(status: PeminjamanStatusState.loading);
  }

  factory PeminjamanState.success(List<Peminjaman> peminjamanList) {
    return PeminjamanState(
      status: PeminjamanStatusState.success,
      peminjamanList: peminjamanList,
      filteredPeminjamanList: peminjamanList,
    );
  }

  factory PeminjamanState.failure(String errorMessage) {
    return PeminjamanState(
      status: PeminjamanStatusState.failure,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    peminjamanList,
    selectedPeminjaman,
    filteredPeminjamanList,
    errorMessage,
    isCreating,
    isUpdating,
    isDeleting,
    isAddingItem,
    isRemovingItem,
    isUpdatingStatus,
    filterStatus,
    searchQuery,
    stats,
    userSearchResults,
    alatSearchResults,
    showForm,
  ];

  PeminjamanState copyWith({
    PeminjamanStatusState? status,
    List<Peminjaman>? peminjamanList,
    Peminjaman? selectedPeminjaman,
    List<Peminjaman>? filteredPeminjamanList,
    String? errorMessage,
    bool? isCreating,
    bool? isUpdating,
    bool? isDeleting,
    bool? isAddingItem,
    bool? isRemovingItem,
    bool? isUpdatingStatus,
    String? filterStatus,
    String? searchQuery,
    Map<String, dynamic>? stats,
    List<AppUser>? userSearchResults,
    List<dynamic>? alatSearchResults,
    bool? showForm,
  }) {
    return PeminjamanState(
      status: status ?? this.status,
      peminjamanList: peminjamanList ?? this.peminjamanList,
      selectedPeminjaman: selectedPeminjaman ?? this.selectedPeminjaman,
      filteredPeminjamanList:
          filteredPeminjamanList ?? this.filteredPeminjamanList,
      errorMessage: errorMessage ?? this.errorMessage,
      isCreating: isCreating ?? this.isCreating,
      isUpdating: isUpdating ?? this.isUpdating,
      isDeleting: isDeleting ?? this.isDeleting,
      isAddingItem: isAddingItem ?? this.isAddingItem,
      isRemovingItem: isRemovingItem ?? this.isRemovingItem,
      isUpdatingStatus: isUpdatingStatus ?? this.isUpdatingStatus,
      filterStatus: filterStatus ?? this.filterStatus,
      searchQuery: searchQuery ?? this.searchQuery,
      stats: stats ?? this.stats,
      userSearchResults: userSearchResults ?? this.userSearchResults,
      alatSearchResults: alatSearchResults ?? this.alatSearchResults,
      showForm: showForm ?? this.showForm,
    );
  }
}
