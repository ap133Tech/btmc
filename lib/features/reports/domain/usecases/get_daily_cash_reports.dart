// lib/features/reports/domain/usecases/get_daily_cash_reports.dart

import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/daily_cash_report.dart';
import '../repositories/reports_repository.dart';

@injectable
class GetDailyCashReports
    extends UseCase<List<DailyCashReport>, GetDailyCashReportsParams> {
  const GetDailyCashReports(this._repository);

  final ReportsRepository _repository;

  @override
  ResultFuture<List<DailyCashReport>> call(GetDailyCashReportsParams params) =>
      _repository.getDailyCashReports(assignmentId: params.assignmentId);
}

class GetDailyCashReportsParams extends Equatable {
  const GetDailyCashReportsParams({this.assignmentId});

  final int? assignmentId;

  @override
  List<Object?> get props => [assignmentId];
}
