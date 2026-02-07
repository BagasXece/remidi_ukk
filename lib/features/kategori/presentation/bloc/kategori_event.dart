import 'package:equatable/equatable.dart';
import '../../domain/entities/kategori.dart';
import '../../domain/entities/sub_kategori.dart';

abstract class KategoriEvent extends Equatable {
  const KategoriEvent();

  @override
  List<Object> get props => [];
}

// Kategori Events
class LoadKategoriEvent extends KategoriEvent {
  const LoadKategoriEvent();
}

class LoadKategoriByIdEvent extends KategoriEvent {
  final String id;

  const LoadKategoriByIdEvent(this.id);

  @override
  List<Object> get props => [id];
}

class CreateKategoriEvent extends KategoriEvent {
  final Kategori kategori;

  const CreateKategoriEvent(this.kategori);

  @override
  List<Object> get props => [kategori];
}

class UpdateKategoriEvent extends KategoriEvent {
  final Kategori kategori;

  const UpdateKategoriEvent(this.kategori);

  @override
  List<Object> get props => [kategori];
}

class DeleteKategoriEvent extends KategoriEvent {
  final String id;

  const DeleteKategoriEvent(this.id);

  @override
  List<Object> get props => [id];
}

// SubKategori Events
class LoadSubKategoriEvent extends KategoriEvent {
  const LoadSubKategoriEvent();
}

class LoadSubKategoriByKategoriIdEvent extends KategoriEvent {
  final String kategoriId;

  const LoadSubKategoriByKategoriIdEvent(this.kategoriId);

  @override
  List<Object> get props => [kategoriId];
}

class CreateSubKategoriEvent extends KategoriEvent {
  final SubKategori subKategori;

  const CreateSubKategoriEvent(this.subKategori);

  @override
  List<Object> get props => [subKategori];
}

class UpdateSubKategoriEvent extends KategoriEvent {
  final SubKategori subKategori;

  const UpdateSubKategoriEvent(this.subKategori);

  @override
  List<Object> get props => [subKategori];
}

class DeleteSubKategoriEvent extends KategoriEvent {
  final String id;

  const DeleteSubKategoriEvent(this.id);

  @override
  List<Object> get props => [id];
}

// Combined Events
class LoadCombinedDataEvent extends KategoriEvent {
  const LoadCombinedDataEvent();
}

class ResetKategoriStateEvent extends KategoriEvent {
  const ResetKategoriStateEvent();
}