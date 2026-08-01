// lib/features/finance/domain/usecases/submit_expense.dart

import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/expense.dart';
import '../repositories/finance_repository.dart';

@injectable
class SubmitExpense extends UseCase<Expense, SubmitExpenseParams> {
  const SubmitExpense(this._repository);

  final FinanceRepository _repository;

  @override
  ResultFuture<Expense> call(SubmitExpenseParams params) =>
      _repository.submitExpense(
        assignmentId: params.assignmentId,
        expenseTypeId: params.expenseTypeId,
        amount: params.amount,
        description: params.description,
      );
}

class SubmitExpenseParams extends Equatable {
  const SubmitExpenseParams({
    required this.assignmentId,
    required this.expenseTypeId,
    required this.amount,
    this.description,
  });

  final int assignmentId;
  final int expenseTypeId;
  final double amount;
  final String? description;

  @override
  List<Object?> get props => [assignmentId, expenseTypeId, amount, description];
}
