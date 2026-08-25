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
        description: params.description,
        documentPaths: params.documentPaths,
      );
}

class ApplyLeaveParams extends Equatable {
  const ApplyLeaveParams({
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.isEmergency,
    this.description,
    this.documentPaths = const [],
  });

  final String startDate;
  final String endDate;
  final String reason;
  final bool isEmergency;
  final String? description;
  final List<String> documentPaths;

  @override
  List<Object?> get props =>
      [startDate, endDate, reason, isEmergency, description, documentPaths];
}
