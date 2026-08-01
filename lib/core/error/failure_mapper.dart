// lib/core/error/failure_mapper.dart

import 'exceptions.dart';
import 'failures.dart';

/// Converts a data-layer [Exception] into a presentation-friendly [Failure].
///
/// Shared by repositories so the mapping stays consistent across features.
Failure mapExceptionToFailure(Object error) {
  return switch (error) {
    UnauthorizedException(:final message) => UnauthorizedFailure(message),
    NetworkException(:final message) => NetworkFailure(message),
    ServerException(:final message, :final statusCode) =>
      ServerFailure(message, statusCode: statusCode),
    CacheException(:final message) => CacheFailure(message),
    _ => const UnknownFailure(),
  };
}
