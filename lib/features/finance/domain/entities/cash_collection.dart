// lib/features/finance/domain/entities/cash_collection.dart

import 'package:equatable/equatable.dart';

import '../../../../core/domain/denomination.dart';

class CashCollection extends Equatable {
  const CashCollection({
    required this.id,
    required this.assignmentId,
    required this.amount,
    required this.createdAt,
    this.conductorId,
    this.denominations = const [],
    this.denominationMismatch = false,
  });

  final int id;
  final int assignmentId;

  /// Amount in rupees (the API returns paise; the model divides by 100).
  final double amount;
  final String createdAt;
  final int? conductorId;

  /// Note-denomination breakdown (v1.2.0: array of {denomination, count}).
  final List<Denomination> denominations;

  /// True if sum(denomination × count) doesn't match [amount] (v1.2.0).
  final bool denominationMismatch;

  @override
  List<Object?> get props => [
        id,
        assignmentId,
        amount,
        createdAt,
        conductorId,
        denominations,
        denominationMismatch,
      ];
}
