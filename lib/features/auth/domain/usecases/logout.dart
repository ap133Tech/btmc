// lib/features/auth/domain/usecases/logout.dart

import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

/// Logs the current user out.
@injectable
class Logout extends UseCase<void, NoParams> {
  const Logout(this._repository);

  final AuthRepository _repository;

  @override
  ResultVoid call(NoParams params) => _repository.logout();
}
