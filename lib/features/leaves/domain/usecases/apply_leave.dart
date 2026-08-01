// lib/features/leaves/domain/usecases/apply_leave.dart

import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/leave_request.dart';
import '../repositories/leaves_repository.dart';

@injectable
class ApplyLeave extends UseCase<LeaveRequest, ApplyLeaveParams> {
  const ApplyLeave(this._repository);

  final LeavesRepository _repository;

  @override
  ResultFuture<LeaveRequest> call(ApplyLeaveParams params) =>
      _repository.applyLeave(
        startDate: params.startDate,
        endDate: params.endDate,
        reason: params.reason,
        isEmergency: params.isEmergency,
        documentPath: params.documentPath,
      );
}

class ApplyLeaveParams extends Equatable {
  const ApplyLeaveParams({
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.isEmergency,
    this.documentPath,
  });

  final String startDate;
  final String endDate;
  final String reason;
  final bool isEmergency;
  final String? documentPath;

  @override
  List<Object?> get props =>
      [startDate, endDate, reason, isEmergency, documentPath];
}
