// lib/features/auth/domain/repositories/auth_repository.dart

import '../../../../core/typedefs/result.dart';
import '../entities/user.dart';

/// Contract the domain layer depends on. The concrete implementation lives in
/// the data layer, keeping the domain free of Dio/storage details.
abstract class AuthRepository {
  /// Requests an OTP for the given [mobileNumber].
  ResultVoid requestOtp(String mobileNumber);

  /// Verifies [otp] for [mobileNumber] and, on success, persists the session
  /// and returns the authenticated [User].
  ResultFuture<User> verifyOtp({
    required String mobileNumber,
    required String otp,
  });

  /// Ends the session locally (and best-effort on the server).
  ResultVoid logout();

  /// Whether a valid session token is currently stored.
  ResultFuture<bool> isAuthenticated();

  /// The cached role name ("Driver" / "Conductor"), or null.
  ResultFuture<String?> cachedRole();
}
