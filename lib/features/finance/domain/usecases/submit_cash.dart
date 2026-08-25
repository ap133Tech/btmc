// lib/features/finance/domain/usecases/submit_cash.dart

import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/domain/denomination.dart';
import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/cash_collection.dart';
import '../repositories/finance_repository.dart';

@injectable
class SubmitCash extends UseCase<CashCollection, SubmitCashParams> {
  const SubmitCash(this._repository);

  final FinanceRepository _repository;

  @override
  ResultFuture<CashCollection> call(SubmitCashParams params) =>
      _repository.submitCash(
        assignmentId: params.assignmentId,
        amount: params.amount,
        denominations: params.denominations,
      );
}

class SubmitCashParams extends Equatable {
  const SubmitCashParams({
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
