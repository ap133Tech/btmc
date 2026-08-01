// lib/features/duty/domain/repositories/duty_repository.dart

import '../../../../core/typedefs/result.dart';
import '../entities/assignment.dart';

abstract class DutyRepository {
  /// Fetches the current user's upcoming duty assignments.
  ResultFuture<List<Assignment>> getAssignments();
}
