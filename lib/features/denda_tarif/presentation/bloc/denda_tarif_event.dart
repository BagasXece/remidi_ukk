import 'package:equatable/equatable.dart';
import '../../domain/entities/denda_tarif.dart';

abstract class DendaTarifEvent extends Equatable {
  const DendaTarifEvent();

  @override
  List<Object?> get props => [];
}

class LoadDendaTarifEvent extends DendaTarifEvent {
  const LoadDendaTarifEvent();
}

class CreateDendaTarifEvent extends DendaTarifEvent {
  final DendaTarif dendaTarif;
  const CreateDendaTarifEvent(this.dendaTarif);

  @override
  List<Object?> get props => [dendaTarif];
}

class UpdateDendaTarifEvent extends DendaTarifEvent {
  final DendaTarif dendaTarif;
  const UpdateDendaTarifEvent(this.dendaTarif);

  @override
  List<Object?> get props => [dendaTarif];
}

class DeleteDendaTarifEvent extends DendaTarifEvent {
  final String id;
  const DeleteDendaTarifEvent(this.id);

  @override
  List<Object?> get props => [id];
}
