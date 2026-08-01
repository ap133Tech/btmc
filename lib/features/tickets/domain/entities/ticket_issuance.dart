// lib/features/tickets/domain/entities/ticket_issuance.dart

import 'package:equatable/equatable.dart';

import 'ticket_book.dart';

/// A ticket book issued to a conductor for an assignment.
class TicketIssuance extends Equatable {
  const TicketIssuance({
    required this.id,
    required this.conductorId,
    required this.assignmentId,
    required this.issuedAt,
    required this.ticketBook,
  });

  final int id;
  final int conductorId;
  final int assignmentId;
  final String issuedAt;
  final TicketBook ticketBook;

  @override
  List<Object?> get props =>
      [id, conductorId, assignmentId, issuedAt, ticketBook];
}
