// lib/core/theme/theme_cubit.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../constants/storage_keys.dart';
import '../storage/prefs_storage.dart';

/// Holds the user's preferred [ThemeMode] and persists it across launches.
///
/// The stored value maps to the `StorageKeys.appTheme` string
/// (`'light' | 'dark' | 'system'`). Registered as a singleton so the whole app
/// shares one instance and the setting survives navigation.
@lazySingleton
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._prefs) : super(_read(_prefs));

  final PrefsStorage _prefs;

  static ThemeMode _read(PrefsStorage prefs) {
    return _decode(prefs.getString(StorageKeys.appTheme));
  }

  /// Persists and applies the selected [ThemeMode] app-wide.
  void setMode(ThemeMode mode) {
    if (mode == state) return;
    _prefs.setString(StorageKeys.appTheme, _encode(mode));
    emit(mode);
  }

  static ThemeMode _decode(String? value) => switch (value) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  static String _encode(ThemeMode mode) => switch (mode) {
    ThemeMode.light => 'light',
    ThemeMode.dark => 'dark',
    ThemeMode.system => 'system',
  };
}
