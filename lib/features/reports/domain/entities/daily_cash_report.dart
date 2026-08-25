// lib/features/reports/domain/entities/daily_cash_report.dart

import 'package:equatable/equatable.dart';

import '../../../../core/domain/denomination.dart';

/// Daily cash reconciliation for an assignment. All money values are in rupees
/// (the API returns paise; the model divides by 100).
class DailyCashReport extends Equatable {
  const DailyCashReport({
    required this.id,
    required this.totalCollection,
    required this.totalExpense,
    required this.netCash,
    required this.createdAt,
    this.assignmentId,
    this.reportDate,
    this.status,
    this.denominations = const [],
    this.denominationMismatch = false,
    this.srtTax,
    this.busesOperated,
  });

  final int id;
  final int? assignmentId;
  final double totalCollection;
  final double totalExpense;
  final double netCash;
  final String createdAt;

  /// Report date (v1.2.0), format YYYY-MM-DD.
  final String? reportDate;

  /// Report status, e.g. "generated" (v1.2.0).
  final String? status;

  /// Denomination breakdown from the linked cash collection (v1.2.0).
  final List<Denomination> denominations;

  /// Whether the denominations don't add up to the total (v1.2.0).
  final bool denominationMismatch;

  /// SRT Tax amount in rupees.
  final double? srtTax;

  /// Number of buses operated on this day.
  final int? busesOperated;

  @override
  List<Object?> get props => [
    id,
    assignmentId,
    totalCollection,
    totalExpense,
    netCash,
    createdAt,
    reportDate,
    status,
    denominations,
    denominationMismatch,
    srtTax,
    busesOperated,
  ];
}
