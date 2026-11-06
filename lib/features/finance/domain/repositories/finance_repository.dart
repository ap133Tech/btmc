import '../../../../core/domain/denomination.dart';
import '../../../../core/typedefs/result.dart';
import '../entities/cash_collection.dart';
import '../entities/expense.dart';
import '../entities/expense_type.dart';

abstract class FinanceRepository {
  /// Reference data for the expense form's type dropdown.
  ResultFuture<List<ExpenseType>> getExpenseTypes();

  ResultFuture<Expense> submitExpense({
    required int assignmentId,
    required int expenseTypeId,
    required double amount,
    String? description,
    String? receiptPath,
  });

  ResultFuture<Expense> updateExpense({
    required int id,
    required int expenseTypeId,
    required double amount,
    String? description,
    String? receiptPath,
  });

  ResultFuture<CashCollection> submitCash({
    required int assignmentId,
    required double amount,
    List<Denomination>? denominations,
  });

  ResultFuture<CashCollection> updateCash({
    required int id,
    required double amount,
    List<Denomination>? denominations,
    String? notes,
  });
}
