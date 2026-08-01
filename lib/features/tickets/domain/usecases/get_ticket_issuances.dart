// lib/features/tickets/domain/usecases/get_ticket_issuances.dart

import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/ticket_issuance.dart';
import '../repositories/tickets_repository.dart';

@injectable
class GetTicketIssuances
    extends UseCase<List<TicketIssuance>, GetTicketIssuancesParams> {
  const GetTicketIssuances(this._repository);

  final TicketsRepository _repository;

  @override
  ResultFuture<List<TicketIssuance>> call(GetTicketIssuancesParams params) =>
      _repository.getTicketIssuances(assignmentId: params.assignmentId);
}

class GetTicketIssuancesParams extends Equatable {
  const GetTicketIssuancesParams({this.assignmentId});

  final int? assignmentId;

  @override
  List<Object?> get props => [assignmentId];
}
