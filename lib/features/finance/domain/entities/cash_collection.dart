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
    this.status,
    this.notes,
    this.updatedAt,
  });

  final int id;
  final int assignmentId;

  /// Amount in rupees (e.g. ₹4250.00).
  final double amount;
  final String createdAt;
  final int? conductorId;

  /// Note-denomination breakdown (array of {denomination, count}).
  final List<Denomination> denominations;

  /// True if sum(denomination × count) doesn't match [amount].
  final bool denominationMismatch;

  final String? status;
  final String? notes;
  final String? updatedAt;

  @override
  List<Object?> get props => [
    id,
    assignmentId,
    amount,
    createdAt,
    conductorId,
    denominations,
    denominationMismatch,
    status,
    notes,
    updatedAt,
  ];
}
