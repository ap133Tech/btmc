import 'package:equatable/equatable.dart';

import '../../../finance/domain/entities/cash_collection.dart';
import '../../../finance/domain/entities/expense.dart';
import 'bus.dart';
import 'bus_route.dart';

/// Status of a duty assignment. Kept as an enum in the domain so the UI and
/// business rules don't depend on raw backend strings.
enum DutyStatus {
  scheduled,
  active,
  completed,
  cancelled,
  unknown;

  static DutyStatus fromApi(String? raw) {
    switch (raw?.toLowerCase()) {
      case 'scheduled':
      case 'assigned':
      case 'pending':
        return DutyStatus.scheduled;
      case 'active':
      case 'in_transit':
      case 'ongoing':
        return DutyStatus.active;
      case 'completed':
      case 'finished':
        return DutyStatus.completed;
      case 'cancelled':
      case 'canceled':
        return DutyStatus.cancelled;
      default:
        return DutyStatus.unknown;
    }
  }
}

/// A duty assigned to the logged-in crew member for a given date.
class Assignment extends Equatable {
  const Assignment({
    required this.id,
    required this.date,
    required this.status,
    required this.bus,
    required this.route,
    this.driverName,
    this.conductorName,
    this.hasCashSubmitted = false,
    this.cashCollection,
    this.hasExpensesSubmitted = false,
    this.expenses = const [],
  });

  final int id;
  final String date;
  final DutyStatus status;
  final Bus bus;
  final BusRoute route;
  final String? driverName;
  final String? conductorName;
  final bool hasCashSubmitted;
  final CashCollection? cashCollection;
  final bool hasExpensesSubmitted;
  final List<Expense> expenses;

  bool get isActive => status == DutyStatus.active;

  @override
  List<Object?> get props => [
    id,
    date,
    status,
    bus,
    route,
    driverName,
    conductorName,
    hasCashSubmitted,
    cashCollection,
    hasExpensesSubmitted,
    expenses,
  ];
}
