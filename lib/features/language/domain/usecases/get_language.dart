import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/language_repository.dart';

@injectable
class GetLanguage extends UseCase<String, NoParams> {
  const GetLanguage(this._repository);

  final LanguageRepository _repository;

  @override
  ResultFuture<String> call(NoParams params) => _repository.getLanguage();
}
