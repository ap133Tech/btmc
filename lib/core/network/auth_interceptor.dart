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
      // Authenticated request: the Sanctum token takes the Authorization
      // header (replacing the Basic credentials set by BasicAuthInterceptor).
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Only a 401 means the session/token is invalid → force logout.
    // A 403 means the token IS valid but the user's role isn't allowed for
    // that resource; that must NOT log the user out.
    if (err.response?.statusCode == 401) {
      final hadToken = await _storage.readToken() != null;
      await _storage.clear();
      if (hadToken) {
        _authEventBus.emitUnauthorized();
      }
    }
    handler.next(err);
  }
}
