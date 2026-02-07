import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import '../../domain/entities/alat.dart';

abstract class AlatEvent extends Equatable {
  const AlatEvent();

  @override
  List<Object> get props => [];
}

class LoadAlatEvent extends AlatEvent {
  const LoadAlatEvent();
}

class LoadAlatByIdEvent extends AlatEvent {
  final String id;

  const LoadAlatByIdEvent(this.id);

  @override
  List<Object> get props => [id];
}

class CreateAlatEvent extends AlatEvent {
  final Alat alat;
  final Uint8List? imageBytes;
  final String? fileName;

  const CreateAlatEvent(this.alat, {this.imageBytes, this.fileName});

  @override
  List<Object> get props => [alat];
}

class CreateBulkAlatEvent extends AlatEvent {
  final Alat alat;
  final int jumlah;
  final Uint8List? imageBytes;
  final String? fileName;

  const CreateBulkAlatEvent({
    required this.alat,
    required this.jumlah,
    this.imageBytes,
    this.fileName,
  });

  @override
  List<Object> get props => [alat, jumlah];
}

class UpdateAlatEvent extends AlatEvent {
  final Alat alat;
  final Uint8List? imageBytes;
  final String? fileName;

  const UpdateAlatEvent(this.alat, {this.imageBytes, this.fileName});

  @override
  List<Object> get props => [alat];
}

class DeleteAlatEvent extends AlatEvent {
  final String id;

  const DeleteAlatEvent(this.id);

  @override
  List<Object> get props => [id];
}

class UploadFotoEvent extends AlatEvent {
  final String alatId;
  final Uint8List imageBytes;
  final String fileName;

  const UploadFotoEvent({
    required this.alatId,
    required this.imageBytes,
    required this.fileName,
  });

  @override
  List<Object> get props => [alatId, fileName];
}

class ResetAlatStateEvent extends AlatEvent {
  const ResetAlatStateEvent();
}
