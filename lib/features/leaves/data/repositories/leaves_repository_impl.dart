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
    String? description,
    List<String> documentPaths = const [],
  }) async {
    try {
      final leave = await _remote.applyLeave(
        startDate: startDate,
        endDate: endDate,
        reason: reason,
        isEmergency: isEmergency,
        description: description,
        documentPaths: documentPaths,
      );
      return Success(leave);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }
}
