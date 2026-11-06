import 'package:injectable/injectable.dart';
import 'package:multiple_result/multiple_result.dart';

import '../../../../core/domain/denomination.dart';
import '../../../../core/error/failure_mapper.dart';
import '../../../../core/typedefs/result.dart';
import '../../domain/entities/cash_collection.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_type.dart';
import '../../domain/repositories/finance_repository.dart';
import '../datasources/finance_remote_data_source.dart';

@Injectable(as: FinanceRepository)
class FinanceRepositoryImpl implements FinanceRepository {
  const FinanceRepositoryImpl(this._remote);

  final FinanceRemoteDataSource _remote;

  @override
  ResultFuture<List<ExpenseType>> getExpenseTypes() async {
    try {
      return Success(await _remote.getExpenseTypes());
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  ResultFuture<Expense> submitExpense({
    required int assignmentId,
    required int expenseTypeId,
    required double amount,
    String? description,
    String? receiptPath,
  }) async {
    try {
      final expense = await _remote.submitExpense({
        'assignment_id': assignmentId,
        'expense_type_id': expenseTypeId,
        'amount': amount,
        'description': description,
        'receipt_path': receiptPath,
      });
      return Success(expense);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  ResultFuture<Expense> updateExpense({
    required int id,
    required int expenseTypeId,
    required double amount,
    String? description,
    String? receiptPath,
  }) async {
    try {
      final expense = await _remote.updateExpense(id, {
        'expense_type_id': expenseTypeId,
        'amount': amount,
        'description': description,
        'receipt_path': receiptPath,
      });
      return Success(expense);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  ResultFuture<CashCollection> submitCash({
    required int assignmentId,
    required double amount,
    List<Denomination>? denominations,
  }) async {
    try {
      final cash = await _remote.submitCash({
        'assignment_id': assignmentId,
        'amount': amount,
        'denominations': denominations?.map((d) => d.toJson()).toList(),
      });
      return Success(cash);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  ResultFuture<CashCollection> updateCash({
    required int id,
    required double amount,
    List<Denomination>? denominations,
    String? notes,
  }) async {
    try {
      final cash = await _remote.updateCash(id, {
        'amount': amount,
        'denominations': denominations?.map((d) => d.toJson()).toList(),
        'notes': notes,
      });
      return Success(cash);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }
}
