// lib/core/storage/storage_module.dart

import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provides the async-initialised [SharedPreferences] instance to the DI graph.
///
/// `@preResolve` makes `configureDependencies()` await the future during
/// startup so the instance is ready synchronously everywhere else.
@module
abstract class StorageModule {
  @preResolve
  Future<SharedPreferences> get prefs => SharedPreferences.getInstance();
}
