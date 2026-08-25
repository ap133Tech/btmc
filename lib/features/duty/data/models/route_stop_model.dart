// lib/features/duty/data/models/route_stop_model.dart

import '../../domain/entities/route_stop.dart';

class RouteStopModel extends RouteStop {
  const RouteStopModel({
    required super.sequenceOrder,
    required super.stopName,
    required super.distanceFromStart,
    super.id,
  });

  factory RouteStopModel.fromJson(Map<String, dynamic> json) {
    return RouteStopModel(
      id: json['id'] as int?,
      sequenceOrder: (json['stop_order'] ?? json['sequence_order'] ?? 0) as int,
      stopName: (json['stop_name'] ?? 'Unknown') as String,
      distanceFromStart: (json['distance_from_start'] ?? 0) as int,
    );
  }
}
