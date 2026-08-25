// lib/features/duty/data/models/assignment_model.dart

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
  });

  factory AssignmentModel.fromJson(Map<String, dynamic> json) {
    final driver = json['driver'];
    final conductor = json['conductor'];
    return AssignmentModel(
      id: json['id'] as int,
      date: (json['assignment_date'] ?? json['date'] ?? '') as String,
      status: DutyStatus.fromApi(json['status'] as String?),
      bus: BusModel.fromJson(json['bus'] as Map<String, dynamic>),
      route: BusRouteModel.fromJson(json['route'] as Map<String, dynamic>),
      driverName: driver is Map ? driver['name'] as String? : null,
      conductorName: conductor is Map ? conductor['name'] as String? : null,
    );
  }
}
