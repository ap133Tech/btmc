// lib/features/duty/domain/usecases/get_assignments.dart

import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/assignment.dart';
import '../repositories/duty_repository.dart';

/// Loads the crew member's duty assignments.
@injectable
class GetAssignments extends UseCase<List<Assignment>, NoParams> {
  const GetAssignments(this._repository);

  final DutyRepository _repository;

  @override
  ResultFuture<List<Assignment>> call(NoParams params) =>
      _repository.getAssignments();
}
