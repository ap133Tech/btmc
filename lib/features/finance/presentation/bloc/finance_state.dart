// lib/features/finance/presentation/bloc/finance_state.dart

part of 'finance_bloc.dart';

enum FinanceStatus { initial, submitting, success, failure }

class FinanceState extends Equatable {
  const FinanceState({
    this.status = FinanceStatus.initial,
    this.expenseTypes = const [],
    this.successMessage,
    this.errorMessage,
  });

  final FinanceStatus status;
  final List<ExpenseType> expenseTypes;
  final String? successMessage;
  final String? errorMessage;

  bool get isSubmitting => status == FinanceStatus.submitting;

  FinanceState copyWith({
    FinanceStatus? status,
    List<ExpenseType>? expenseTypes,
    String? successMessage,
    String? errorMessage,
  }) {
    return FinanceState(
      status: status ?? this.status,
      expenseTypes: expenseTypes ?? this.expenseTypes,
      successMessage: successMessage,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props =>
      [status, expenseTypes, successMessage, errorMessage];
}
