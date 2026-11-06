import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/domain/denomination.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/expense_type.dart';
import '../../domain/usecases/get_expense_types.dart';
import '../../domain/usecases/submit_cash.dart';
import '../../domain/usecases/submit_expense.dart';
import '../../domain/usecases/update_cash.dart';
import '../../domain/usecases/update_expense.dart';

part 'finance_event.dart';
part 'finance_state.dart';

@injectable
class FinanceBloc extends Bloc<FinanceEvent, FinanceState> {
  FinanceBloc(
    this._getExpenseTypes,
    this._submitExpense,
    this._updateExpense,
    this._submitCash,
    this._updateCash,
  ) : super(const FinanceState()) {
    on<ExpenseTypesRequested>(_onExpenseTypesRequested);
    on<ExpenseSubmitted>(_onExpenseSubmitted);
    on<ExpenseUpdated>(_onExpenseUpdated);
    on<CashSubmitted>(_onCashSubmitted);
    on<CashUpdated>(_onCashUpdated);
  }

  final GetExpenseTypes _getExpenseTypes;
  final SubmitExpense _submitExpense;
  final UpdateExpense _updateExpense;
  final SubmitCash _submitCash;
  final UpdateCash _updateCash;

  Future<void> _onExpenseTypesRequested(
    ExpenseTypesRequested event,
    Emitter<FinanceState> emit,
  ) async {
    final result = await _getExpenseTypes(const NoParams());
    result.when(
      (types) => emit(state.copyWith(expenseTypes: types)),
      (failure) => emit(
        state.copyWith(
          status: FinanceStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }

  Future<void> _onExpenseSubmitted(
    ExpenseSubmitted event,
    Emitter<FinanceState> emit,
  ) async {
    emit(state.copyWith(status: FinanceStatus.submitting));
    final result = await _submitExpense(
      SubmitExpenseParams(
        assignmentId: event.assignmentId,
        expenseTypeId: event.expenseTypeId,
        amount: event.amount,
        description: event.description,
        receiptPath: event.receiptPath,
      ),
    );
    result.when(
      (_) => emit(
        state.copyWith(
          status: FinanceStatus.success,
          successMessage: 'Expense submitted successfully',
        ),
      ),
      (failure) => emit(
        state.copyWith(
          status: FinanceStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }

  Future<void> _onExpenseUpdated(
    ExpenseUpdated event,
    Emitter<FinanceState> emit,
  ) async {
    emit(state.copyWith(status: FinanceStatus.submitting));
    final result = await _updateExpense(
      UpdateExpenseParams(
        id: event.id,
        expenseTypeId: event.expenseTypeId,
        amount: event.amount,
        description: event.description,
        receiptPath: event.receiptPath,
      ),
    );
    result.when(
      (_) => emit(
        state.copyWith(
          status: FinanceStatus.success,
          successMessage: 'Expense updated successfully',
        ),
      ),
      (failure) => emit(
        state.copyWith(
          status: FinanceStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }

  Future<void> _onCashSubmitted(
    CashSubmitted event,
    Emitter<FinanceState> emit,
  ) async {
    emit(state.copyWith(status: FinanceStatus.submitting));
    final result = await _submitCash(
      SubmitCashParams(
        assignmentId: event.assignmentId,
        amount: event.amount,
        denominations: event.denominations,
      ),
    );
    result.when(
      (_) => emit(
        state.copyWith(
          status: FinanceStatus.success,
          successMessage: 'Cash collection submitted successfully',
        ),
      ),
      (failure) => emit(
        state.copyWith(
          status: FinanceStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }

  Future<void> _onCashUpdated(
    CashUpdated event,
    Emitter<FinanceState> emit,
  ) async {
    emit(state.copyWith(status: FinanceStatus.submitting));
    final result = await _updateCash(
      UpdateCashParams(
        id: event.id,
        amount: event.amount,
        denominations: event.denominations,
        notes: event.notes,
      ),
    );
    result.when(
      (_) => emit(
        state.copyWith(
          status: FinanceStatus.success,
          successMessage: 'Cash collection updated successfully',
        ),
      ),
      (failure) => emit(
        state.copyWith(
          status: FinanceStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }
}
