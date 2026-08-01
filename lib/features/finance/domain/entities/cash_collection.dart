// lib/features/finance/domain/entities/cash_collection.dart

import 'package:equatable/equatable.dart';

class CashCollection extends Equatable {
  const CashCollection({
    required this.id,
    required this.assignmentId,
    required this.amount,
    required this.createdAt,
    this.conductorId,
    this.denominations,
  });

  final int id;
  final int assignmentId;
  final double amount;
  final String createdAt;
  final int? conductorId;

  /// Note-denomination -> count breakdown, e.g. {"500": 8, "100": 2}.
  final Map<String, int>? denominations;

  @override
  List<Object?> get props =>
      [id, assignmentId, amount, createdAt, conductorId, denominations];
}
