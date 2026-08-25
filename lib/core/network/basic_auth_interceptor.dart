// lib/core/network/basic_auth_interceptor.dart

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../config/app_config.dart';

/// Sets HTTP Basic Auth in the `Authorization` header. Per the updated
/// contract, Basic is only required on the OTP endpoints (which have no token);
/// the [AuthInterceptor] overwrites this with the Sanctum `Bearer` token on
/// authenticated routes, so those stay Bearer-only.
@injectable
class BasicAuthInterceptor extends Interceptor {
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    if (AppConfig.basicAuthEnabled) {
      final creds = base64Encode(
        utf8.encode(
          '${AppConfig.basicAuthUser}:${AppConfig.basicAuthPassword}',
        ),
      );

      // Per the (updated) contract, Basic Auth is only needed on the OTP
      // endpoints, which carry no token. So we set Basic here and the
      // AuthInterceptor overwrites it with `Bearer <token>` on authenticated
      // requests — leaving authenticated routes as Bearer-only.
      options.headers['Authorization'] = 'Basic $creds';
    }
    handler.next(options);
  }
}
