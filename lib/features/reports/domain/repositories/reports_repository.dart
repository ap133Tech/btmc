// lib/features/reports/domain/repositories/reports_repository.dart

import '../../../../core/typedefs/result.dart';
import '../entities/daily_cash_report.dart';

abstract class ReportsRepository {
  /// Daily cash reports for the user, optionally filtered by [assignmentId].
  ResultFuture<List<DailyCashReport>> getDailyCashReports({int? assignmentId});
}
