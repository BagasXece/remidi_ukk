import 'package:equatable/equatable.dart';
import 'package:peminjaman_alat_app/features/peminjaman/domain/entities/peminjaman.dart';
import 'package:peminjaman_alat_app/features/peminjaman/domain/entities/peminjaman_item.dart';
import 'package:peminjaman_alat_app/features/peminjaman/domain/entities/peminjaman_status.dart';

abstract class PeminjamanEvent extends Equatable {
  const PeminjamanEvent();

  @override
  List<Object?> get props => [];
}

// Load Events
class LoadPeminjamanEvent extends PeminjamanEvent {
  final String? filterStatus;
  final String? searchQuery;
  final String? userId;

  const LoadPeminjamanEvent({this.filterStatus, this.searchQuery, this.userId});

  @override
  List<Object?> get props => [filterStatus, searchQuery, userId];
}

class LoadPeminjamanByIdEvent extends PeminjamanEvent {
  final String id;

  const LoadPeminjamanByIdEvent(this.id);

  @override
  List<Object> get props => [id];
}

// CRUD Events
class CreatePeminjamanEvent extends PeminjamanEvent {
  final String peminjamId;
  final List<PeminjamanItem> items;

  const CreatePeminjamanEvent({required this.peminjamId, required this.items});

  @override
  List<Object> get props => [peminjamId, items];
}

class UpdatePeminjamanEvent extends PeminjamanEvent {
  final Peminjaman peminjaman;

  const UpdatePeminjamanEvent(this.peminjaman);

  @override
  List<Object> get props => [peminjaman];
}

class DeletePeminjamanEvent extends PeminjamanEvent {
  final String id;

  const DeletePeminjamanEvent(this.id);

  @override
  List<Object> get props => [id];
}

// Item Events
class AddPeminjamanItemEvent extends PeminjamanEvent {
  final String peminjamanId;
  final String alatId;
  final DateTime jatuhTempo;

  const AddPeminjamanItemEvent({
    required this.peminjamanId,
    required this.alatId,
    required this.jatuhTempo,
  });

  @override
  List<Object> get props => [peminjamanId, alatId, jatuhTempo];
}

class RemovePeminjamanItemEvent extends PeminjamanEvent {
  final String itemId;

  const RemovePeminjamanItemEvent(this.itemId);

  @override
  List<Object> get props => [itemId];
}

// Status Events
class UpdatePeminjamanStatusEvent extends PeminjamanEvent {
  final String peminjamanId;
  final PeminjamanStatus newStatus;
  final String userId;

  const UpdatePeminjamanStatusEvent({
    required this.peminjamanId,
    required this.newStatus,
    required this.userId,
  });

  @override
  List<Object> get props => [peminjamanId, newStatus, userId];
}

class UpdateItemStatusEvent extends PeminjamanEvent {
  final String itemId;
  final PeminjamanItemStatus newStatus;

  const UpdateItemStatusEvent({required this.itemId, required this.newStatus});

  @override
  List<Object> get props => [itemId, newStatus];
}

// Search Events
class SearchUsersEvent extends PeminjamanEvent {
  final String query;

  const SearchUsersEvent(this.query);

  @override
  List<Object> get props => [query];
}

class SearchAvailableAlatEvent extends PeminjamanEvent {
  final String query;

  const SearchAvailableAlatEvent(this.query);

  @override
  List<Object> get props => [query];
}

// Stats Events
class LoadPeminjamanStatsEvent extends PeminjamanEvent {
  const LoadPeminjamanStatsEvent();
}

// Reset Events
class ResetPeminjamanStateEvent extends PeminjamanEvent {
  const ResetPeminjamanStateEvent();
}

class SelectPeminjamanEvent extends PeminjamanEvent {
  final Peminjaman? peminjaman;

  const SelectPeminjamanEvent(this.peminjaman);

  @override
  List<Object> get props => [peminjaman ?? Peminjaman.create(peminjamId: '')];
}
