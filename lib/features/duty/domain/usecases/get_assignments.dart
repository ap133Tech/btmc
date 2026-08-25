// lib/features/duty/domain/usecases/get_assignments.dart

import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/paginated_assignments.dart';
import '../repositories/duty_repository.dart';
import 'assignment_params.dart';

/// Loads the crew member's duty assignments.
@injectable
class GetAssignments extends UseCase<PaginatedAssignments, AssignmentParams> {
  const GetAssignments(this._repository);

  final DutyRepository _repository;

  @override
  ResultFuture<PaginatedAssignments> call(AssignmentParams params) =>
      _repository.getAssignments(params);
}
