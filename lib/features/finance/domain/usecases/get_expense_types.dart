// lib/features/finance/domain/usecases/get_expense_types.dart

import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/expense_type.dart';
import '../repositories/finance_repository.dart';

@injectable
class GetExpenseTypes extends UseCase<List<ExpenseType>, NoParams> {
  const GetExpenseTypes(this._repository);

  final FinanceRepository _repository;

  @override
  ResultFuture<List<ExpenseType>> call(NoParams params) =>
      _repository.getExpenseTypes();
}
