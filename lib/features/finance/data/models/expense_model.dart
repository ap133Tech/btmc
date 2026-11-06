import '../../domain/entities/expense.dart';

class ExpenseModel extends Expense {
  const ExpenseModel({
    required super.id,
    required super.assignmentId,
    required super.expenseTypeId,
    required super.amount,
    required super.createdAt,
    super.expenseTypeName,
    super.description,
    super.receiptUrl,
    super.status,
    super.updatedAt,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    double parsedAmount = 0.0;
    if (json['amount_inr'] != null) {
      parsedAmount = (json['amount_inr'] as num).toDouble();
    } else if (json['amount_paise'] != null) {
      parsedAmount = (json['amount_paise'] as num).toDouble() / 100;
    } else if (json['amount'] != null) {
      final rawAmount = double.parse(json['amount'].toString());
      parsedAmount = rawAmount / 100;
    }

    String? expenseTypeName;
    if (json['expense_type'] is String) {
      expenseTypeName = json['expense_type'] as String;
    } else if (json['expense_type'] is Map) {
      expenseTypeName = (json['expense_type'] as Map)['name'] as String?;
    } else if (json['expense_type_name'] != null) {
      expenseTypeName = json['expense_type_name'] as String?;
    }

    return ExpenseModel(
      id: int.parse(json['id'].toString()),
      assignmentId: json['assignment_id'] != null
          ? int.parse(json['assignment_id'].toString())
          : 0,
      expenseTypeId: json['expense_type_id'] != null
          ? int.parse(json['expense_type_id'].toString())
          : 0,
      expenseTypeName: expenseTypeName,
      amount: parsedAmount,
      createdAt: (json['created_at'] ?? '') as String,
      description: json['description'] as String?,
      receiptUrl: json['receipt_url'] as String?,
      status: json['status'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }
}
