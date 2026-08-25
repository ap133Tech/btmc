// lib/features/tickets/data/models/ticket_issuance_model.dart

import '../../domain/entities/ticket_issuance.dart';
import 'ticket_book_model.dart';

class TicketIssuanceModel extends TicketIssuance {
  const TicketIssuanceModel({
    required super.id,
    super.conductorId,
    super.assignmentId,
    super.issuedAt,
    required super.ticketBook,
  });

  factory TicketIssuanceModel.fromJson(Map<String, dynamic> json) {
    return TicketIssuanceModel(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      conductorId: int.tryParse(json['conductor_id']?.toString() ?? ''),
      assignmentId: int.tryParse(json['assignment_id']?.toString() ?? ''),
      issuedAt: json['issued_at'] as String?,
      ticketBook: TicketBookModel.fromJson(
        json['ticket_book'] as Map<String, dynamic>,
      ),
    );
  }
}
