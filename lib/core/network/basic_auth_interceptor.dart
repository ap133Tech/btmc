// lib/core/network/basic_auth_interceptor.dart

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../config/app_config.dart';

/// Adds the Nginx HTTP Basic Auth credentials (Layer 1) to every request.
///
/// The contract requires Basic Auth on ALL requests while Sanctum's bearer
/// token owns the standard `Authorization` header, so Basic Auth is sent via
/// `Proxy-Authorization` to avoid a conflict.
@injectable
class BasicAuthInterceptor extends Interceptor {
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    final creds = base64Encode(
      utf8.encode('${AppConfig.basicAuthUser}:${AppConfig.basicAuthPassword}'),
    );
    options.headers['Proxy-Authorization'] = 'Basic $creds';
    handler.next(options);
  }
}
