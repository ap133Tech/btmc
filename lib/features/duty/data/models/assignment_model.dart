import '../../../finance/data/models/cash_collection_model.dart';
import '../../../finance/data/models/expense_model.dart';
import '../../domain/entities/assignment.dart';
import 'bus_model.dart';
import 'bus_route_model.dart';

class AssignmentModel extends Assignment {
  const AssignmentModel({
    required super.id,
    required super.date,
    required super.status,
    required super.bus,
    required super.route,
    super.driverName,
    super.conductorName,
    super.hasCashSubmitted,
    super.cashCollection,
    super.hasExpensesSubmitted,
    super.expenses,
  });

  factory AssignmentModel.fromJson(Map<String, dynamic> json) {
    final driver = json['driver'];
    final conductor = json['conductor'];

    CashCollectionModel? cashCollection;
    if (json['cash_collection'] is Map<String, dynamic>) {
      cashCollection = CashCollectionModel.fromJson(
        json['cash_collection'] as Map<String, dynamic>,
      );
    }

    final expenses = (json['expenses'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .map((e) => ExpenseModel.fromJson(e))
        .toList();

    final hasCashSubmitted =
        json['has_cash_submitted'] as bool? ?? (cashCollection != null);

    final hasExpensesSubmitted =
        json['has_expenses_submitted'] as bool? ?? (expenses.isNotEmpty);

    return AssignmentModel(
      id: json['id'] as int,
      date: (json['assignment_date'] ?? json['date'] ?? '') as String,
      status: DutyStatus.fromApi(json['status'] as String?),
      bus: BusModel.fromJson(json['bus'] as Map<String, dynamic>),
      route: BusRouteModel.fromJson(json['route'] as Map<String, dynamic>),
      driverName: driver is Map ? driver['name'] as String? : null,
      conductorName: conductor is Map ? conductor['name'] as String? : null,
      hasCashSubmitted: hasCashSubmitted,
      cashCollection: cashCollection,
      hasExpensesSubmitted: hasExpensesSubmitted,
      expenses: expenses,
    );
  }
}
