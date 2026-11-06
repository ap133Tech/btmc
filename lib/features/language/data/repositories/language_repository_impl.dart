import 'package:injectable/injectable.dart';
import 'package:multiple_result/multiple_result.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/typedefs/result.dart';
import '../../domain/repositories/language_repository.dart';
import '../datasources/language_local_data_source.dart';

@Injectable(as: LanguageRepository)
class LanguageRepositoryImpl implements LanguageRepository {
  const LanguageRepositoryImpl(this._localDataSource);

  final LanguageLocalDataSource _localDataSource;

  @override
  ResultFuture<String> getLanguage() async {
    try {
      final code = _localDataSource.getLanguage();
      return Success(code);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  ResultFuture<void> setLanguage(String code) async {
    try {
      await _localDataSource.setLanguage(code);
      return const Success(null);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }
}
