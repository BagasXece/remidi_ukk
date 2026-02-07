import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/create_user.dart';
import '../../domain/usecases/delete_user.dart';
import '../../domain/usecases/get_users.dart';
import '../../domain/usecases/update_user.dart';
import 'user_event.dart';
import 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final GetUsers getUsersUseCase;
  final CreateUser createUserUseCase;
  final UpdateUser updateUserUseCase;
  final DeleteUser deleteUserUseCase;

  UserBloc({
    required this.getUsersUseCase,
    required this.createUserUseCase,
    required this.updateUserUseCase,
    required this.deleteUserUseCase,
  }) : super(const UserState()) {
    on<LoadUsersEvent>(_onLoadUsers);
    on<CreateUserEvent>(_onCreateUser);
    on<UpdateUserEvent>(_onUpdateUser);
    on<DeleteUserEvent>(_onDeleteUser);
  }

  Future<void> _onLoadUsers(
    LoadUsersEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(state.copyWith(status: UserBlocStatus.loading));
    try {
      final users = await getUsersUseCase.execute();
      emit(state.copyWith(status: UserBlocStatus.success, users: users));
    } catch (e) {
      emit(
        state.copyWith(
          status: UserBlocStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onCreateUser(
    CreateUserEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(state.copyWith(status: UserBlocStatus.loading));
    try {
      await createUserUseCase.execute(event.user, event.password);
      add(LoadUsersEvent());
    } catch (e) {
      emit(
        state.copyWith(
          status: UserBlocStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onUpdateUser(
    UpdateUserEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(state.copyWith(status: UserBlocStatus.loading));
    try {
      await updateUserUseCase.execute(event.user);
      add(LoadUsersEvent());
    } catch (e) {
      emit(
        state.copyWith(
          status: UserBlocStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onDeleteUser(
    DeleteUserEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(state.copyWith(status: UserBlocStatus.loading));
    try {
      await deleteUserUseCase.execute(event.id);
      add(LoadUsersEvent());
    } catch (e) {
      emit(
        state.copyWith(
          status: UserBlocStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
