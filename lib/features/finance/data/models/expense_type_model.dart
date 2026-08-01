// lib/features/finance/data/models/expense_type_model.dart

import '../../domain/entities/expense_type.dart';

class ExpenseTypeModel extends ExpenseType {
  const ExpenseTypeModel({required super.id, required super.name});

  factory ExpenseTypeModel.fromJson(Map<String, dynamic> json) {
    return ExpenseTypeModel(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }
}
