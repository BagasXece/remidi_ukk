import 'package:equatable/equatable.dart';
import '../../domain/entities/denda_tarif.dart';

enum DendaTarifStatus { initial, loading, success, failure }

class DendaTarifState extends Equatable {
  final DendaTarifStatus status;
  final List<DendaTarif> dendaTarifList;
  final String? errorMessage;
  final bool isCreating;
  final bool isUpdating;
  final bool isDeleting;

  const DendaTarifState({
    this.status = DendaTarifStatus.initial,
    this.dendaTarifList = const [],
    this.errorMessage,
    this.isCreating = false,
    this.isUpdating = false,
    this.isDeleting = false,
  });

  DendaTarifState copyWith({
    DendaTarifStatus? status,
    List<DendaTarif>? dendaTarifList,
    String? errorMessage,
    bool? isCreating,
    bool? isUpdating,
    bool? isDeleting,
  }) {
    return DendaTarifState(
      status: status ?? this.status,
      dendaTarifList: dendaTarifList ?? this.dendaTarifList,
      errorMessage: errorMessage ?? this.errorMessage,
      isCreating: isCreating ?? this.isCreating,
      isUpdating: isUpdating ?? this.isUpdating,
      isDeleting: isDeleting ?? this.isDeleting,
    );
  }

  @override
  List<Object?> get props => [
    status,
    dendaTarifList,
    errorMessage,
    isCreating,
    isUpdating,
    isDeleting,
  ];
}
