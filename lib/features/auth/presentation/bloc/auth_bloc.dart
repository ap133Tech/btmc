// lib/features/auth/presentation/bloc/auth_bloc.dart

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../device/domain/usecases/remove_device_token.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/check_auth_status.dart';
import '../../domain/usecases/get_cached_role.dart';
import '../../domain/usecases/logout.dart';
import '../../domain/usecases/request_otp.dart';
import '../../domain/usecases/verify_otp.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// Orchestrates the auth use cases and exposes a single [AuthState] to the UI.
@injectable
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(
    this._requestOtp,
    this._verifyOtp,
    this._logout,
    this._checkAuthStatus,
    this._removeDeviceToken,
    this._getCachedRole,
  ) : super(const AuthState()) {
    on<AuthStatusChecked>(_onStatusChecked);
    on<AuthOtpRequested>(_onOtpRequested);
    on<AuthOtpVerified>(_onOtpVerified);
    on<AuthLoggedOut>(_onLoggedOut);
  }

  final RequestOtp _requestOtp;
  final VerifyOtp _verifyOtp;
  final Logout _logout;
  final CheckAuthStatus _checkAuthStatus;
  final RemoveDeviceToken _removeDeviceToken;
  final GetCachedRole _getCachedRole;

  Future<void> _onStatusChecked(
    AuthStatusChecked event,
    Emitter<AuthState> emit,
  ) async {
    final result = await _checkAuthStatus(const NoParams());
    await result.when(
      (isAuthenticated) async {
        if (!isAuthenticated) {
          emit(state.copyWith(status: AuthStatus.unauthenticated));
          return;
        }
        // Restore the cached role so role-based UI works on cold start.
        final roleResult = await _getCachedRole(const NoParams());
        final role = roleResult.tryGetSuccess();
        emit(state.copyWith(status: AuthStatus.authenticated, role: role));
      },
      (_) async => emit(state.copyWith(status: AuthStatus.unauthenticated)),
    );
  }

  Future<void> _onOtpRequested(
    AuthOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading));
    final result = await _requestOtp(
      RequestOtpParams(mobileNumber: event.mobileNumber),
    );
    result.when(
      (_) => emit(state.copyWith(status: AuthStatus.otpSent)),
      (failure) => emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }

  Future<void> _onOtpVerified(
    AuthOtpVerified event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading));
    final result = await _verifyOtp(
      VerifyOtpParams(mobileNumber: event.mobileNumber, otp: event.otp),
    );
    result.when(
      (user) => emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          role: user.role,
        ),
      ),
      (failure) => emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }

  Future<void> _onLoggedOut(
    AuthLoggedOut event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading));
    // Best-effort: unregister this device's push token before ending session.
    await _removeDeviceToken(const NoParams());
    await _logout(const NoParams());
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }
}
