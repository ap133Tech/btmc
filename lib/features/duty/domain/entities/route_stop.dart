// lib/features/duty/domain/entities/route_stop.dart

import 'package:equatable/equatable.dart';

/// A single stop along a [BusRoute].
class RouteStop extends Equatable {
  const RouteStop({
    required this.sequenceOrder,
    required this.stopName,
    required this.distanceFromStart,
    this.id,
  });

  final int? id;
  final int sequenceOrder;
  final String stopName;
  final int distanceFromStart;

  @override
  List<Object?> get props => [id, sequenceOrder, stopName, distanceFromStart];
}
