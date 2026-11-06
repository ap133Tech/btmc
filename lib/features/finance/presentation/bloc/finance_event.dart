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

class ExpenseUpdated extends FinanceEvent {
  const ExpenseUpdated({
    required this.id,
    required this.expenseTypeId,
    required this.amount,
    this.description,
    this.receiptPath,
  });

  final int id;
  final int expenseTypeId;
  final double amount;
  final String? description;
  final String? receiptPath;

  @override
  List<Object?> get props => [
    id,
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

class CashUpdated extends FinanceEvent {
  const CashUpdated({
    required this.id,
    required this.amount,
    this.denominations,
    this.notes,
  });

  final int id;
  final double amount;
  final List<Denomination>? denominations;
  final String? notes;

  @override
  List<Object?> get props => [id, amount, denominations, notes];
}
