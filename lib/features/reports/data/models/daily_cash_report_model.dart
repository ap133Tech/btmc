// lib/features/reports/data/models/daily_cash_report_model.dart

import '../../domain/entities/daily_cash_report.dart';

class DailyCashReportModel extends DailyCashReport {
  const DailyCashReportModel({
    required super.id,
    required super.assignmentId,
    required super.totalCollection,
    required super.totalExpense,
    required super.netCashDeposited,
    required super.createdAt,
  });

  factory DailyCashReportModel.fromJson(Map<String, dynamic> json) {
    return DailyCashReportModel(
      id: json['id'] as int,
      assignmentId: json['assignment_id'] as int,
      totalCollection: double.parse(json['total_collection'].toString()),
      totalExpense: double.parse(json['total_expense'].toString()),
      netCashDeposited: double.parse(json['net_cash_deposited'].toString()),
      createdAt: json['created_at'] as String,
    );
  }
}
