// lib/features/duty/domain/repositories/duty_repository.dart

import '../../../../core/typedefs/result.dart';
import '../entities/paginated_assignments.dart';
import '../usecases/assignment_params.dart';

abstract class DutyRepository {
  /// Fetches the current user's duty assignments with optional filters.
  ResultFuture<PaginatedAssignments> getAssignments(AssignmentParams params);
}
