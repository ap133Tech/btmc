// lib/features/reports/domain/entities/daily_cash_report.dart

import 'package:equatable/equatable.dart';

/// Daily cash reconciliation for an assignment.
class DailyCashReport extends Equatable {
  const DailyCashReport({
    required this.id,
    required this.assignmentId,
    required this.totalCollection,
    required this.totalExpense,
    required this.netCashDeposited,
    required this.createdAt,
  });

  final int id;
  final int assignmentId;
  final double totalCollection;
  final double totalExpense;
  final double netCashDeposited;
  final String createdAt;

  @override
  List<Object?> get props => [
        id,
        assignmentId,
        totalCollection,
        totalExpense,
        netCashDeposited,
        createdAt,
      ];
}
