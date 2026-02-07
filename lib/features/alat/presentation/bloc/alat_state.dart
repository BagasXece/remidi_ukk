import 'package:equatable/equatable.dart';
import '../../domain/entities/alat.dart';

enum AlatStatus { initial, loading, success, failure }

class AlatState extends Equatable {
  final AlatStatus status;
  final List<Alat> alatList;
  final Alat? selectedAlat;
  final String? errorMessage;
  final bool isCreating;
  final bool isUpdating;
  final bool isDeleting;
  final bool isUploading;

  const AlatState({
    this.status = AlatStatus.initial,
    this.alatList = const [],
    this.selectedAlat,
    this.errorMessage,
    this.isCreating = false,
    this.isUpdating = false,
    this.isDeleting = false,
    this.isUploading = false,
  });

  factory AlatState.initial() {
    return const AlatState(
      status: AlatStatus.initial,
      alatList: [],
    );
  }

  factory AlatState.loading() {
    return const AlatState(
      status: AlatStatus.loading,
    );
  }

  factory AlatState.success(List<Alat> alatList) {
    return AlatState(
      status: AlatStatus.success,
      alatList: alatList,
    );
  }

  factory AlatState.failure(String errorMessage) {
    return AlatState(
      status: AlatStatus.failure,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    alatList,
    selectedAlat,
    errorMessage,
    isCreating,
    isUpdating,
    isDeleting,
    isUploading,
  ];

  AlatState copyWith({
    AlatStatus? status,
    List<Alat>? alatList,
    Alat? selectedAlat,
    String? errorMessage,
    bool? isCreating,
    bool? isUpdating,
    bool? isDeleting,
    bool? isUploading,
  }) {
    return AlatState(
      status: status ?? this.status,
      alatList: alatList ?? this.alatList,
      selectedAlat: selectedAlat ?? this.selectedAlat,
      errorMessage: errorMessage ?? this.errorMessage,
      isCreating: isCreating ?? this.isCreating,
      isUpdating: isUpdating ?? this.isUpdating,
      isDeleting: isDeleting ?? this.isDeleting,
      isUploading: isUploading ?? this.isUploading,
    );
  }
}