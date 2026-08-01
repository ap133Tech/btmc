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
      sequenceOrder: json['sequence_order'] as int,
      stopName: json['stop_name'] as String,
      distanceFromStart: json['distance_from_start'] as int,
    );
  }
}
