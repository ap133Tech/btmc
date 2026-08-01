// lib/features/leaves/data/repositories/leaves_repository_impl.dart

import 'package:injectable/injectable.dart';
import 'package:multiple_result/multiple_result.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/typedefs/result.dart';
import '../../domain/entities/leave_request.dart';
import '../../domain/repositories/leaves_repository.dart';
import '../datasources/leaves_remote_data_source.dart';

@Injectable(as: LeavesRepository)
class LeavesRepositoryImpl implements LeavesRepository {
  const LeavesRepositoryImpl(this._remote);

  final LeavesRemoteDataSource _remote;

  @override
  ResultFuture<List<LeaveRequest>> getLeaves() async {
    try {
      return Success(await _remote.getLeaves());
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  ResultFuture<LeaveRequest> applyLeave({
    required String startDate,
    required String endDate,
    required String reason,
    required bool isEmergency,
    String? documentPath,
  }) async {
    try {
      final leave = await _remote.applyLeave({
        'start_date': startDate,
        'end_date': endDate,
        'reason': reason,
        'is_emergency': isEmergency,
        'document_path': ?documentPath,
      });
      return Success(leave);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }
}
