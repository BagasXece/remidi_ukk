import 'package:equatable/equatable.dart';
import '../../models/user_model.dart';

enum AuthStatus { initial, loading, success, failure, loggedOut }

class AuthState extends Equatable {
  final AuthStatus status;
  final AppUser? user;
  final String? errorMessage;
  final bool isAuthenticated;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
    this.isAuthenticated = false,
  });

  factory AuthState.initial() {
    return const AuthState(
      status: AuthStatus.initial,
      isAuthenticated: false,
    );
  }

  factory AuthState.loading() {
    return const AuthState(
      status: AuthStatus.loading,
      isAuthenticated: false,
    );
  }

  factory AuthState.success(AppUser user) {
    return AuthState(
      status: AuthStatus.success,
      user: user,
      isAuthenticated: true,
    );
  }

  factory AuthState.failure(String errorMessage) {
    return AuthState(
      status: AuthStatus.failure,
      errorMessage: errorMessage,
      isAuthenticated: false,
    );
  }

  factory AuthState.loggedOut() {
    return const AuthState(
      status: AuthStatus.loggedOut,
      isAuthenticated: false,
    );
  }

  bool get isAdmin => user?.isAdmin ?? false;
  bool get isPetugas => user?.isPetugas ?? false;
  bool get isPeminjam => user?.isPeminjam ?? false;

  @override
  List<Object?> get props => [status, user, errorMessage, isAuthenticated];

  AuthState copyWith({
    AuthStatus? status,
    AppUser? user,
    String? errorMessage,
    bool? isAuthenticated,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}