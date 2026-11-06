import '../../../../core/typedefs/result.dart';

abstract class LanguageRepository {
  ResultFuture<String> getLanguage();
  ResultFuture<void> setLanguage(String code);
}
