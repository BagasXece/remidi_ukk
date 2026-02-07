import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:peminjaman_alat_app/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;
  late final SharedPreferences _prefs;
  StreamSubscription? _authSubscription;

  AuthBloc({required this.authRepository}) : super(AuthState.initial()) {
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthCheckStatus>(_onCheckStatus);
    on<AuthPasswordResetRequested>(_onPasswordResetRequested);

    // Initialize SharedPreferences
    _initSharedPreferences();

    // Check initial auth status
    add(AuthCheckStatus());
  }

  Future<void> _initSharedPreferences() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    // Emit clean loading state without previous user data
    emit(AuthState.loading());

    try {
      final user = await authRepository.login(
        event.email.trim(),
        event.password,
      );

      // Save user data to SharedPreferences
      await _saveUserData(user);

      emit(AuthState.success(user));
    } catch (e) {
      // Ensure previous user data is cleared on login failure
      emit(AuthState.failure(e.toString()));
    }
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    // Emit clean loading state during logout
    emit(AuthState.loading());

    try {
      await authRepository.logout();
      await _clearUserData();
      emit(AuthState.loggedOut());
    } catch (e) {
      // If logout fails, still clear local state but show error
      await _clearUserData();
      emit(AuthState.failure('Logout failed: ${e.toString()}'));
    }
  }

  Future<void> _onCheckStatus(
    AuthCheckStatus event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final isLoggedIn = await authRepository.isLoggedIn();

      if (isLoggedIn) {
        final user = await authRepository.getCurrentUser();
        if (user != null && user.isActive) {
          emit(AuthState.success(user));
        } else {
          await authRepository.logout();
          await _clearUserData();
          emit(AuthState.loggedOut());
        }
      } else {
        emit(AuthState.loggedOut());
      }
    } catch (e) {
      emit(AuthState.loggedOut());
    }
  }

  Future<void> _onPasswordResetRequested(
    AuthPasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await authRepository.resetPassword(event.email);
    } catch (e) {
      emit(AuthState.failure('Password reset failed: ${e.toString()}'));
    }
  }

  Future<void> _saveUserData(AppUser user) async {
    await _prefs.setString('user_id', user.id);
    await _prefs.setString('user_email', user.email);
    await _prefs.setString('user_display_name', user.displayName);
    await _prefs.setString('user_role', user.roleString);
    await _prefs.setBool('user_is_active', user.isActive);
  }

  Future<void> _clearUserData() async {
    await _prefs.remove('user_id');
    await _prefs.remove('user_email');
    await _prefs.remove('user_display_name');
    await _prefs.remove('user_role');
    await _prefs.remove('user_is_active');
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
