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
      id: int.parse(json['id'].toString()),
      assignmentId: int.parse(json['assignment_id'].toString()),
      expenseTypeId: int.parse(json['expense_type_id'].toString()),
      amount: double.parse(json['amount'].toString()),
      createdAt: json['created_at'] as String,
      description: json['description'] as String?,
    );
  }
}
