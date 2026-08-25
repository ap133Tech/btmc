// lib/features/auth/domain/usecases/get_cached_role.dart

import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

/// Reads the locally cached role ("Driver" / "Conductor") for role-based UI.
@injectable
class GetCachedRole extends UseCase<String?, NoParams> {
  const GetCachedRole(this._repository);

  final AuthRepository _repository;

  @override
  ResultFuture<String?> call(NoParams params) => _repository.cachedRole();
}
