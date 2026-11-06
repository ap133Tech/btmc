import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/language_repository.dart';

@injectable
class SetLanguage extends UseCase<void, String> {
  const SetLanguage(this._repository);

  final LanguageRepository _repository;

  @override
  ResultFuture<void> call(String params) => _repository.setLanguage(params);
}
