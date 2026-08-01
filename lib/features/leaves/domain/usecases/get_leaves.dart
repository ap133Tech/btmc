// lib/features/leaves/domain/usecases/get_leaves.dart

import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/leave_request.dart';
import '../repositories/leaves_repository.dart';

@injectable
class GetLeaves extends UseCase<List<LeaveRequest>, NoParams> {
  const GetLeaves(this._repository);

  final LeavesRepository _repository;

  @override
  ResultFuture<List<LeaveRequest>> call(NoParams params) =>
      _repository.getLeaves();
}
