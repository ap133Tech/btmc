// lib/core/error/exceptions.dart

// Exceptions are thrown inside the data layer (data sources) and translated
// into Failures by the repositories. They should never leak to the
// presentation layer.

class ServerException implements Exception {
  ServerException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'ServerException($statusCode): $message';
}

class NetworkException implements Exception {
  NetworkException([this.message = 'No internet connection']);

  final String message;

  @override
  String toString() => 'NetworkException: $message';
}

class UnauthorizedException implements Exception {
  UnauthorizedException([this.message = 'Unauthorized']);

  final String message;

  @override
  String toString() => 'UnauthorizedException: $message';
}

/// HTTP 403 — authenticated, but the user's role is not allowed for this action.
class ForbiddenException implements Exception {
  ForbiddenException([this.message = 'Access denied for your role']);

  final String message;

  @override
  String toString() => 'ForbiddenException: $message';
}

class CacheException implements Exception {
  CacheException([this.message = 'Cache error']);

  final String message;

  @override
  String toString() => 'CacheException: $message';
}

/// HTTP 422 — Form validation failed on the server.
class ValidationException implements Exception {
  ValidationException(this.message, {this.errors = const {}});

  final String message;

  /// Field-specific error messages (e.g. {'mobile_number': ['Invalid format']}).
  final Map<String, dynamic> errors;

  @override
  String toString() => 'ValidationException: $message';
}
