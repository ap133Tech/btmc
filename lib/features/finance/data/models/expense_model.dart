// lib/features/finance/data/models/expense_model.dart

import '../../domain/entities/expense.dart';

class ExpenseModel extends Expense {
  const ExpenseModel({
    required super.id,
    required super.assignmentId,
    required super.expenseTypeId,
    required super.amount,
    required super.createdAt,
    super.description,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['id'] as int,
      assignmentId: json['assignment_id'] as int,
      expenseTypeId: json['expense_type_id'] as int,
      amount: double.parse(json['amount'].toString()),
      createdAt: json['created_at'] as String,
      description: json['description'] as String?,
    );
  }
}
