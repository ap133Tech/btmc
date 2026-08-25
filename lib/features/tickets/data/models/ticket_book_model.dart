// lib/features/tickets/data/models/ticket_book_model.dart

import '../../domain/entities/ticket_book.dart';

class TicketBookModel extends TicketBook {
  const TicketBookModel({
    required super.id,
    super.bookNumber,
    required super.startSerial,
    required super.endSerial,
  });

  factory TicketBookModel.fromJson(Map<String, dynamic> json) {
    return TicketBookModel(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      bookNumber: (json['series_prefix'] ?? json['book_number']) as String?,
      startSerial:
          int.tryParse(
            (json['start_number'] ?? json['start_serial'])?.toString() ?? '0',
          ) ??
          0,
      endSerial:
          int.tryParse(
            (json['end_number'] ?? json['end_serial'])?.toString() ?? '0',
          ) ??
          0,
    );
  }
}
