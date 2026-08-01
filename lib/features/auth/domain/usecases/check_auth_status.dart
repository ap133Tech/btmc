// lib/features/auth/domain/usecases/check_auth_status.dart

import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

/// Checks whether there is a valid session (used by the splash screen).
@injectable
class CheckAuthStatus extends UseCase<bool, NoParams> {
  const CheckAuthStatus(this._repository);

  final AuthRepository _repository;

  @override
  ResultFuture<bool> call(NoParams params) => _repository.isAuthenticated();
}
