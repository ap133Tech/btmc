import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/expense.dart';
import '../repositories/finance_repository.dart';

@injectable
class UpdateExpense extends UseCase<Expense, UpdateExpenseParams> {
  const UpdateExpense(this._repository);

  final FinanceRepository _repository;

  @override
  ResultFuture<Expense> call(UpdateExpenseParams params) =>
      _repository.updateExpense(
        id: params.id,
        expenseTypeId: params.expenseTypeId,
        amount: params.amount,
        description: params.description,
        receiptPath: params.receiptPath,
      );
}

class UpdateExpenseParams extends Equatable {
  const UpdateExpenseParams({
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
