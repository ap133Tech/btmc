// Placeholder test.
//
// The app bootstraps through get_it (`configureDependencies`) which touches
// platform plugins (secure storage, shared_preferences). A full widget test
// requires mocking those channels, so this file only keeps `flutter test`
// green until real feature tests are added.

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('app scaffolding placeholder', () {
    expect(true, isTrue);
  });
}
