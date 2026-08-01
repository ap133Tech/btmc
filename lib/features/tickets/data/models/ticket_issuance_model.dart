// lib/features/tickets/data/models/ticket_issuance_model.dart

import '../../domain/entities/ticket_issuance.dart';
import 'ticket_book_model.dart';

class TicketIssuanceModel extends TicketIssuance {
  const TicketIssuanceModel({
    required super.id,
    required super.conductorId,
    required super.assignmentId,
    required super.issuedAt,
    required super.ticketBook,
  });

  factory TicketIssuanceModel.fromJson(Map<String, dynamic> json) {
    return TicketIssuanceModel(
      id: json['id'] as int,
      conductorId: json['conductor_id'] as int,
      assignmentId: json['assignment_id'] as int,
      issuedAt: json['issued_at'] as String,
      ticketBook: TicketBookModel.fromJson(
        json['ticket_book'] as Map<String, dynamic>,
      ),
    );
  }
}
