// lib/features/finance/presentation/bloc/finance_event.dart

part of 'finance_bloc.dart';

sealed class FinanceEvent extends Equatable {
  const FinanceEvent();

  @override
  List<Object?> get props => [];
}

/// Load the expense-type options for the dropdown.
class ExpenseTypesRequested extends FinanceEvent {
  const ExpenseTypesRequested();
}

class ExpenseSubmitted extends FinanceEvent {
  const ExpenseSubmitted({
    required this.assignmentId,
    required this.expenseTypeId,
    required this.amount,
    this.description,
    this.receiptPath,
  });

  final int assignmentId;
  final int expenseTypeId;
  final double amount;
  final String? description;
  final String? receiptPath;

  @override
  List<Object?> get props => [
    assignmentId,
    expenseTypeId,
    amount,
    description,
    receiptPath,
  ];
}

class CashSubmitted extends FinanceEvent {
  const CashSubmitted({
    required this.assignmentId,
    required this.amount,
    this.denominations,
  });

  final int assignmentId;
  final double amount;
  final List<Denomination>? denominations;

  @override
  List<Object?> get props => [assignmentId, amount, denominations];
}
