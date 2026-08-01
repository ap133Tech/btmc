// lib/core/network/auth_interceptor.dart

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../storage/secure_storage.dart';
import 'auth_event_bus.dart';

/// Attaches the bearer token to every request and reacts to auth errors by
/// clearing the session and notifying the app through [AuthEventBus].
@injectable
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._storage, this._authEventBus);

  final SecureStorage _storage;
  final AuthEventBus _authEventBus;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storage.readToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final status = err.response?.statusCode;
    if (status == 401 || status == 403) {
      // Session died server-side: wipe local creds and let the router react.
      await _storage.clear();
      _authEventBus.emitUnauthorized();
    }
    handler.next(err);
  }
}
