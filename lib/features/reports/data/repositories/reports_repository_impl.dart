// lib/features/reports/data/repositories/reports_repository_impl.dart

import 'package:injectable/injectable.dart';
import 'package:multiple_result/multiple_result.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/typedefs/result.dart';
import '../../domain/entities/daily_cash_report.dart';
import '../../domain/repositories/reports_repository.dart';
import '../datasources/reports_remote_data_source.dart';

@Injectable(as: ReportsRepository)
class ReportsRepositoryImpl implements ReportsRepository {
  const ReportsRepositoryImpl(this._remote);

  final ReportsRemoteDataSource _remote;

  @override
  ResultFuture<List<DailyCashReport>> getDailyCashReports({
    int? assignmentId,
  }) async {
    try {
      return Success(
        await _remote.getDailyCashReports(assignmentId: assignmentId),
      );
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }
}
