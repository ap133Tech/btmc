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
      final message = _extractMessage(error.response?.data) ??
          'Request failed with status $status';
      if (status == 401 || status == 403) {
        throw UnauthorizedException(message);
      }
      throw ServerException(message, statusCode: status);
    case DioExceptionType.unknown:
      throw ServerException(error.message ?? 'Unexpected network error');
  }
}

/// Best-effort extraction of a human readable message from an API error body.
String? _extractMessage(dynamic data) {
  if (data is Map<String, dynamic>) {
    final message = data['message'] ?? data['error'];
    if (message is String && message.isNotEmpty) return message;
  }
  return null;
}
