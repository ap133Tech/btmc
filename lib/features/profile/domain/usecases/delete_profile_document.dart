// lib/features/profile/domain/usecases/delete_profile_document.dart

import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/profile_repository.dart';

@injectable
class DeleteProfileDocument extends UseCase<void, int> {
  const DeleteProfileDocument(this._repository);

  final ProfileRepository _repository;

  @override
  ResultFuture<void> call(int params) => _repository.deleteDocument(params);
}
