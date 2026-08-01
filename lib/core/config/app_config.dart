// lib/core/config/app_config.dart

class AppConfig {
  /// Backend base URL including the `/api` prefix that every endpoint uses.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://165.22.214.182/api',
  );

  // --- Layer 1: Nginx HTTP Basic Auth (applies to every request) ------------
  // The real password is shared out-of-band; pass it via --dart-define in CI /
  // run configs. Defaults are placeholders for local wiring only.
  static const String basicAuthUser = String.fromEnvironment(
    'BASIC_AUTH_USER',
    defaultValue: 'internal',
  );

  static const String basicAuthPassword = String.fromEnvironment(
    'BASIC_AUTH_PASSWORD',
    defaultValue: '',
  );
}
