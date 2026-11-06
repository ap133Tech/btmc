import '../../domain/entities/bus_route.dart';
import 'route_fare_model.dart';
import 'route_stop_model.dart';

class BusRouteModel extends BusRoute {
  const BusRouteModel({
    required super.id,
    required super.name,
    required super.startLocation,
    required super.endLocation,
    required super.totalKm,
    required super.stops,
    super.routeFares,
  });

  factory BusRouteModel.fromJson(Map<String, dynamic> json) {
    final stops = (json['stops'] as List? ?? [])
        .map((s) => RouteStopModel.fromJson(s as Map<String, dynamic>))
        .toList();

    final routeFares = (json['route_fares'] as List? ?? [])
        .map((f) => RouteFareModel.fromJson(f as Map<String, dynamic>))
        .toList();

    String startLoc = (json['start_location'] ?? '').toString();
    String endLoc = (json['end_location'] ?? '').toString();
    String totalKm = (json['total_km'] ?? '').toString();

    if (startLoc.isEmpty || startLoc == 'N/A') {
      if (stops.isNotEmpty) {
        startLoc = stops.first.stopName;
      } else {
        startLoc = 'N/A';
      }
    }

    if (endLoc.isEmpty || endLoc == 'N/A') {
      if (stops.isNotEmpty) {
        endLoc = stops.last.stopName;
      } else {
        endLoc = 'N/A';
      }
    }

    if (totalKm.isEmpty || totalKm == '0' || totalKm == 'N/A') {
      if (stops.isNotEmpty && stops.last.distanceFromStart > 0) {
        totalKm = stops.last.distanceFromStart.toString();
      } else {
        totalKm = '0';
      }
    }

    return BusRouteModel(
      id: json['id'] as int,
      name: (json['name'] ?? 'N/A') as String,
      startLocation: startLoc,
      endLocation: endLoc,
      totalKm: totalKm,
      stops: stops,
      routeFares: routeFares,
    );
  }
}
