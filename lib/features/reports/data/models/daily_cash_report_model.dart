// lib/features/reports/data/models/daily_cash_report_model.dart

import '../../../../core/domain/denomination.dart';
import '../../domain/entities/daily_cash_report.dart';

class DailyCashReportModel extends DailyCashReport {
  const DailyCashReportModel({
    required super.id,
    required super.totalCollection,
    required super.totalExpense,
    required super.netCash,
    required super.createdAt,
    super.assignmentId,
    super.reportDate,
    super.status,
    super.denominations,
    super.denominationMismatch,
    super.srtTax,
    super.busesOperated,
  });

  /// Money values are in paise (integer) → convert to rupees.
  static double _paiseToRupees(dynamic v) {
    final paise = double.tryParse(v?.toString() ?? '0') ?? 0.0;
    return paise / 100;
  }

  factory DailyCashReportModel.fromJson(Map<String, dynamic> json) {
    return DailyCashReportModel(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      assignmentId: int.tryParse(json['assignment_id']?.toString() ?? ''),
      totalCollection: _paiseToRupees(
        json['gross_balance'] ?? json['total_collection'],
      ),
      totalExpense: _paiseToRupees(
        json['total_expenses'] ?? json['total_expense'],
      ),
      netCash: _paiseToRupees(
        json['net_balance'] ?? json['net_cash'] ?? json['net_cash_deposited'],
      ),
      createdAt: json['created_at'] as String? ?? '',
      reportDate: json['report_date'] as String?,
      status: json['status'] as String?,
      denominations: parseDenominations(json['denominations']),
      denominationMismatch: json['denomination_mismatch'] as bool? ?? false,
      srtTax: json['srt_tax'] != null ? _paiseToRupees(json['srt_tax']) : null,
      busesOperated: int.tryParse(json['buses_operated']?.toString() ?? ''),
    );
  }
}
