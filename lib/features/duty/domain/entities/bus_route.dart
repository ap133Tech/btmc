import 'package:equatable/equatable.dart';

import 'route_fare.dart';
import 'route_stop.dart';

/// The route a duty runs on, including its ordered stops and fares.
class BusRoute extends Equatable {
  const BusRoute({
    required this.id,
    required this.name,
    required this.startLocation,
    required this.endLocation,
    required this.totalKm,
    required this.stops,
    this.routeFares = const [],
  });

  final int id;
  final String name;
  final String startLocation;
  final String endLocation;
  final String totalKm;
  final List<RouteStop> stops;
  final List<RouteFare> routeFares;

  @override
  List<Object?> get props => [
    id,
    name,
    startLocation,
    endLocation,
    totalKm,
    stops,
    routeFares,
  ];
}
