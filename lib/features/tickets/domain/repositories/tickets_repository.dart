// lib/features/tickets/domain/repositories/tickets_repository.dart

import '../../../../core/typedefs/result.dart';
import '../entities/ticket_issuance.dart';

abstract class TicketsRepository {
  /// Ticket books issued to the conductor, optionally filtered by assignment.
  ResultFuture<List<TicketIssuance>> getTicketIssuances({int? assignmentId});
}
