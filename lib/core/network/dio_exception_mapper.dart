// lib/core/network/dio_exception_mapper.dart

import 'package:dio/dio.dart';

import '../error/exceptions.dart';

/// Translates a low-level [DioException] into one of our domain exceptions.
///
/// Data sources call this so they never have to reason about Dio internals,
/// and repositories can map the resulting exception to a `Failure`.
Never mapDioException(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      throw NetworkException('Connection timed out. Please try again.');
    case DioExceptionType.connectionError:
      throw NetworkException();
    case DioExceptionType.badCertificate:
      throw ServerException('Bad SSL certificate');
    case DioExceptionType.cancel:
      throw ServerException('Request cancelled');
    case DioExceptionType.badResponse:
      final status = error.response?.statusCode;
      final message =
          _extractMessage(error.response?.data) ??
          'Request failed with status $status';
      if (status == 401) {
        throw UnauthorizedException(message);
      }
      if (status == 403) {
        throw ForbiddenException(message);
      }
      if (status == 422) {
        final errors = _extractErrors(error.response?.data);
        throw ValidationException(message, errors: errors);
      }
      throw ServerException(message, statusCode: status);
    case DioExceptionType.unknown:
      throw ServerException(error.message ?? 'Unexpected network error');
  }
}

/// Best-effort extraction of a human readable message from an API error body.
String? _extractMessage(dynamic data) {
  if (data is Map<String, dynamic>) {
    // 1. Check top-level message or error keys.
    final msg = data['message'] ?? data['error'];
    if (msg is String && msg.isNotEmpty) return msg;

    // 2. Check Laravel-style validation errors object.
    if (data['errors'] is Map) {
      final errors = data['errors'] as Map<String, dynamic>;
      if (errors.isNotEmpty) {
        final firstField = errors.values.first;
        if (firstField is List && firstField.isNotEmpty) {
          return firstField.first.toString();
        }
        return firstField.toString();
      }
    }
  }
  if (data is String && data.isNotEmpty) return data;
  return null;
}

Map<String, dynamic> _extractErrors(dynamic data) {
  if (data is Map<String, dynamic> && data['errors'] is Map) {
    return data['errors'] as Map<String, dynamic>;
  }
  return const {};
}
