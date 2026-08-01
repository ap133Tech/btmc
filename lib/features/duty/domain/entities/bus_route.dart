// lib/features/duty/domain/entities/bus_route.dart

import 'package:equatable/equatable.dart';

import 'route_stop.dart';

/// The route a duty runs on, including its ordered stops.
class BusRoute extends Equatable {
  const BusRoute({
    required this.id,
    required this.name,
    required this.startLocation,
    required this.endLocation,
    required this.totalKm,
    required this.stops,
  });

  final int id;
  final String name;
  final String startLocation;
  final String endLocation;
  final String totalKm;
  final List<RouteStop> stops;

  @override
  List<Object?> get props => [
        id,
        name,
        startLocation,
        endLocation,
        totalKm,
        stops,
      ];
}
