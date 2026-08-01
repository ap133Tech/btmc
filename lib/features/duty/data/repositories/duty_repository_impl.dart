// lib/features/duty/data/repositories/duty_repository_impl.dart

import 'package:injectable/injectable.dart';
import 'package:multiple_result/multiple_result.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/typedefs/result.dart';
import '../../domain/entities/assignment.dart';
import '../../domain/repositories/duty_repository.dart';
import '../datasources/duty_remote_data_source.dart';

@Injectable(as: DutyRepository)
class DutyRepositoryImpl implements DutyRepository {
  const DutyRepositoryImpl(this._remote);

  final DutyRemoteDataSource _remote;

  @override
  ResultFuture<List<Assignment>> getAssignments() async {
    try {
      return Success(await _remote.getAssignments());
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }
}
