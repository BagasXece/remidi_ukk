import 'package:equatable/equatable.dart';
import '../../../../models/user_model.dart';

abstract class UserEvent extends Equatable {
  const UserEvent();

  @override
  List<Object?> get props => [];
}

class LoadUsersEvent extends UserEvent {}

class CreateUserEvent extends UserEvent {
  final AppUser user;
  final String password;

  const CreateUserEvent({required this.user, required this.password});

  @override
  List<Object> get props => [user, password];
}

class UpdateUserEvent extends UserEvent {
  final AppUser user;

  const UpdateUserEvent({required this.user});

  @override
  List<Object> get props => [user];
}

class DeleteUserEvent extends UserEvent {
  final String id;

  const DeleteUserEvent({required this.id});

  @override
  List<Object> get props => [id];
}
