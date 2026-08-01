// lib/features/duty/data/models/bus_route_model.dart

import '../../domain/entities/bus_route.dart';
import 'route_stop_model.dart';

class BusRouteModel extends BusRoute {
  const BusRouteModel({
    required super.id,
    required super.name,
    required super.startLocation,
    required super.endLocation,
    required super.totalKm,
    required super.stops,
  });

  factory BusRouteModel.fromJson(Map<String, dynamic> json) {
    final stops = (json['stops'] as List? ?? [])
        .map((s) => RouteStopModel.fromJson(s as Map<String, dynamic>))
        .toList();
    return BusRouteModel(
      id: json['id'] as int,
      name: json['name'] as String,
      startLocation: json['start_location'] as String,
      endLocation: json['end_location'] as String,
      totalKm: json['total_km'].toString(),
      stops: stops,
    );
  }
}
