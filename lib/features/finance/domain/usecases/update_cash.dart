import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/domain/denomination.dart';
import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/cash_collection.dart';
import '../repositories/finance_repository.dart';

@injectable
class UpdateCash extends UseCase<CashCollection, UpdateCashParams> {
  const UpdateCash(this._repository);

  final FinanceRepository _repository;

  @override
  ResultFuture<CashCollection> call(UpdateCashParams params) =>
      _repository.updateCash(
        id: params.id,
        amount: params.amount,
        denominations: params.denominations,
        notes: params.notes,
      );
}

class UpdateCashParams extends Equatable {
  const UpdateCashParams({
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
