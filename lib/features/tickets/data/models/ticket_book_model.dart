// lib/features/tickets/data/models/ticket_book_model.dart

import '../../domain/entities/ticket_book.dart';

class TicketBookModel extends TicketBook {
  const TicketBookModel({
    required super.id,
    required super.bookNumber,
    required super.startSerial,
    required super.endSerial,
  });

  factory TicketBookModel.fromJson(Map<String, dynamic> json) {
    return TicketBookModel(
      id: json['id'] as int,
      bookNumber: json['book_number'] as String,
      startSerial: json['start_serial'] as int,
      endSerial: json['end_serial'] as int,
    );
  }
}
