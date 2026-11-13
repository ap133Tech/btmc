// tool/generate_license.dart
import 'dart:io';

import '../lib/core/config/license_verifier.dart';

/// Command line tool for generating signed license tokens for CPMA.
///
/// Usage:
///   `dart run tool/generate_license.dart YYYY-MM-DD`
/// Example:
///   `dart run tool/generate_license.dart 2026-11-25`
void main(List<String> args) {
  if (args.isEmpty) {
    print('----------------------------------------------------');
    print('  CPMA Offline License Token Generator');
    print('----------------------------------------------------');
    print('Usage: dart run tool/generate_license.dart <YYYY-MM-DD>');
    print('Example: dart run tool/generate_license.dart 2026-11-25\n');
    exit(1);
  }

  final expiryDateStr = args[0].trim();
  try {
    DateTime.parse(expiryDateStr);
  } catch (_) {
    print(
      'Error: Invalid date format "$expiryDateStr". Use YYYY-MM-DD (e.g. 2026-11-25)',
    );
    exit(1);
  }

  final token = LicenseVerifier.createToken(expiryDateStr);

  print('\n====================================================');
  print('  LICENSE TOKEN GENERATED SUCCESSFULLY');
  print('====================================================');
  print('Target Expiry Date : $expiryDateStr');
  print('Generated Token    : $token');
  print('----------------------------------------------------');
  print('Run or build command:');
  print('  flutter run --dart-define=LICENSE_TOKEN=$token');
  print(
    '  flutter build apk --dart-define=LICENSE_TOKEN=$token --obfuscate --split-debug-info=build/app/outputs/symbols',
  );
  print('====================================================\n');
}
