import 'package:injectable/injectable.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/storage/prefs_storage.dart';

abstract class LanguageLocalDataSource {
  String getLanguage();
  Future<bool> setLanguage(String code);
}

@Injectable(as: LanguageLocalDataSource)
class LanguageLocalDataSourceImpl implements LanguageLocalDataSource {
  const LanguageLocalDataSourceImpl(this._prefs);

  final PrefsStorage _prefs;

  @override
  String getLanguage() {
    return _prefs.getString(StorageKeys.appLanguage) ?? 'en';
  }

  @override
  Future<bool> setLanguage(String code) {
    return _prefs.setString(StorageKeys.appLanguage, code);
  }
}
