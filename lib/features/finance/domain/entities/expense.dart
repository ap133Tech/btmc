// lib/features/finance/domain/entities/expense.dart

import 'package:equatable/equatable.dart';

class Expense extends Equatable {
  const Expense({
    required this.id,
    required this.assignmentId,
    required this.expenseTypeId,
    required this.amount,
    required this.createdAt,
    this.description,
  });

  final int id;
  final int assignmentId;
  final int expenseTypeId;
  final double amount;
  final String createdAt;
  final String? description;

  @override
  List<Object?> get props =>
      [id, assignmentId, expenseTypeId, amount, createdAt, description];
}
