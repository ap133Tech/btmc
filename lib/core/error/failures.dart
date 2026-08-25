// lib/core/error/failures.dart

import 'package:equatable/equatable.dart';

/// Base class for all failures surfaced to the domain/presentation layers.
///
/// Failures are the "expected" errors of the app (server errors, no network,
/// validation, etc). They are always wrapped in a [Result] so callers are
/// forced to handle them explicitly instead of relying on try/catch.
abstract class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// The server responded with a non-2xx status code or an unexpected payload.
class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.statusCode});

  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

/// The device is offline or the request timed out.
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection']);
}

/// The session is invalid/expired (HTTP 401/403).
class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([
    super.message = 'Session expired. Please log in again.',
  ]);
}

/// The user is authenticated but their role is not permitted for this action.
class ForbiddenFailure extends Failure {
  const ForbiddenFailure([
    super.message = 'This section is not available for your role.',
  ]);
}

/// Something went wrong while reading/writing local storage.
class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Local storage error']);
}

/// Client-side validation failed before hitting the network.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {this.errors = const {}});

  /// Optional field-specific error messages.
  final Map<String, dynamic> errors;

  @override
  List<Object?> get props => [message, errors];
}

/// Fallback for anything we did not explicitly categorise.
class UnknownFailure extends Failure {
  const UnknownFailure([
    super.message = 'Something went wrong. Please try again.',
  ]);
}
