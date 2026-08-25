// lib/features/leaves/domain/repositories/leaves_repository.dart

import '../../../../core/typedefs/result.dart';
import '../entities/leave_request.dart';

abstract class LeavesRepository {
  /// Returns the user's leave requests.
  ResultFuture<List<LeaveRequest>> getLeaves();

  /// Applies for a new leave and returns the created request.
  ResultFuture<LeaveRequest> applyLeave({
    required String startDate,
    required String endDate,
    required String reason,
    required bool isEmergency,
    String? description,
    List<String> documentPaths,
  });
}
