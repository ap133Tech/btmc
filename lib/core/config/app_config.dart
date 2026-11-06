// lib/core/config/app_config.dart

class AppConfig {
  /// Backend base URL including the `/api` prefix that every endpoint uses.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://newpremtransit.com/api',
  );

  // --- Layer 1: Nginx HTTP Basic Auth (applies to every request) ------------
  // The real password is shared out-of-band; pass it via --dart-define in CI /
  // run configs. Defaults are placeholders for local wiring only.
  static const String basicAuthUser = String.fromEnvironment(
    'BASIC_AUTH_USER',
    defaultValue: 'internal',
  );

  // NOTE: This is an internal-tool shared secret provided by the backend team.
  // It defaults here so the app works out of the box, but prefer overriding it
  // per environment with --dart-define=BASIC_AUTH_PASSWORD=... and rotating it
  // if it ever leaks. Do not reuse this value for anything else.
  static const String basicAuthPassword = String.fromEnvironment(
    'BASIC_AUTH_PASSWORD',
    defaultValue: '0VQixnwcNs+s2m3vnJBMW5kDYyx+UTYs',
  );

  /// Basic Auth is only sent once real credentials are supplied (via
  /// --dart-define). The backend hasn't enabled the Nginx Basic Auth gate yet,
  /// so until then we skip the header entirely instead of sending an empty one.
  ///
  /// When the backend switches it on, just build/run with:
  ///   `--dart-define=BASIC_AUTH_PASSWORD=your_secret`
  /// and this flips to true automatically — no code change required.
  static bool get basicAuthEnabled => basicAuthPassword.isNotEmpty;

  // --- License & Expiration Settings ---------------------------------------
  /// Set this to [false] after receiving full payment to disable the license check.
  static const bool enableLicenseCheck = true;

  /// Target date after which the app will be blocked (21 October 2026).
  static final DateTime licenseExpiryDate = DateTime(2026, 11, 25);

  /// Returns true if license check is enabled AND current date is after expiry date.
  static bool get isLicenseExpired {
    if (!enableLicenseCheck) return false;
    return DateTime.now().isAfter(licenseExpiryDate);
  }
}
