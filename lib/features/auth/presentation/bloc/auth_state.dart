// lib/features/auth/presentation/bloc/auth_state.dart

part of 'auth_bloc.dart';

enum AuthStatus {
  /// Startup, status not yet resolved.
  initial,

  /// A request is in flight.
  loading,

  /// OTP was sent successfully; waiting for the user to enter it.
  otpSent,

  /// A valid session exists.
  authenticated,

  /// No valid session.
  unauthenticated,

  /// The last action failed; see [AuthState.errorMessage].
  failure,
}

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.role,
    this.errorMessage,
  });

  final AuthStatus status;
  final User? user;

  /// Cached role name ("Driver" / "Conductor"); available even on cold start.
  final String? role;
  final String? errorMessage;

  bool get isLoading => status == AuthStatus.loading;

  bool get isConductor => (role ?? user?.role)?.toLowerCase() == 'conductor';
  bool get isDriver => (role ?? user?.role)?.toLowerCase() == 'driver';

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? role,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      role: role ?? this.role,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, user, role, errorMessage];
}
