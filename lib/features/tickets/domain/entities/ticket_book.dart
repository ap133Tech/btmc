// lib/features/tickets/domain/entities/ticket_book.dart

import 'package:equatable/equatable.dart';

/// A physical ticket book with its serial range.
class TicketBook extends Equatable {
  const TicketBook({
    required this.id,
    required this.bookNumber,
    required this.startSerial,
    required this.endSerial,
  });

  final int id;
  final String bookNumber;
  final int startSerial;
  final int endSerial;

  int get ticketCount => endSerial - startSerial + 1;

  @override
  List<Object?> get props => [id, bookNumber, startSerial, endSerial];
}
