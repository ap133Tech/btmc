// lib/features/tickets/data/repositories/tickets_repository_impl.dart

import 'package:injectable/injectable.dart';
import 'package:multiple_result/multiple_result.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/typedefs/result.dart';
import '../../domain/entities/ticket_issuance.dart';
import '../../domain/repositories/tickets_repository.dart';
import '../datasources/tickets_remote_data_source.dart';

@Injectable(as: TicketsRepository)
class TicketsRepositoryImpl implements TicketsRepository {
  const TicketsRepositoryImpl(this._remote);

  final TicketsRemoteDataSource _remote;

  @override
  ResultFuture<List<TicketIssuance>> getTicketIssuances({
    int? assignmentId,
  }) async {
    try {
      return Success(
        await _remote.getTicketIssuances(assignmentId: assignmentId),
      );
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }
}
