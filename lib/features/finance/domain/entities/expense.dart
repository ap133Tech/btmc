import 'package:equatable/equatable.dart';

class Expense extends Equatable {
  const Expense({
    required this.id,
    required this.assignmentId,
    required this.expenseTypeId,
    required this.amount,
    required this.createdAt,
    this.expenseTypeName,
    this.description,
    this.receiptUrl,
    this.status,
    this.updatedAt,
  });

  final int id;
  final int assignmentId;
  final int expenseTypeId;

  /// Human readable expense category name (e.g. "Diesel / Fuel").
  final String? expenseTypeName;

  /// Amount in INR rupees.
  final double amount;
  final String createdAt;
  final String? description;
  final String? receiptUrl;
  final String? status;
  final String? updatedAt;

  @override
  List<Object?> get props => [
    id,
    assignmentId,
    expenseTypeId,
    expenseTypeName,
    amount,
    createdAt,
    description,
    receiptUrl,
    status,
    updatedAt,
  ];
}
