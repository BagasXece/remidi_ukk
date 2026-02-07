import 'package:equatable/equatable.dart';
import '../../../../models/user_model.dart';

enum UserBlocStatus { initial, loading, success, error }

class UserState extends Equatable {
  final List<AppUser> users;
  final UserBlocStatus status;
  final String? errorMessage;

  const UserState({
    this.users = const [],
    this.status = UserBlocStatus.initial,
    this.errorMessage,
  });

  UserState copyWith({
    List<AppUser>? users,
    UserBlocStatus? status,
    String? errorMessage,
  }) {
    return UserState(
      users: users ?? this.users,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [users, status, errorMessage];
}
