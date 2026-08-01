// lib/features/auth/presentation/bloc/auth_event.dart

part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Fired on app start (splash) to decide where to route.
class AuthStatusChecked extends AuthEvent {
  const AuthStatusChecked();
}

/// User submitted their mobile number to receive an OTP.
class AuthOtpRequested extends AuthEvent {
  const AuthOtpRequested(this.mobileNumber);

  final String mobileNumber;

  @override
  List<Object?> get props => [mobileNumber];
}

/// User submitted the OTP to verify and log in.
class AuthOtpVerified extends AuthEvent {
  const AuthOtpVerified({required this.mobileNumber, required this.otp});

  final String mobileNumber;
  final String otp;

  @override
  List<Object?> get props => [mobileNumber, otp];
}

/// User (or an interceptor 401) requested logout.
class AuthLoggedOut extends AuthEvent {
  const AuthLoggedOut();
}
