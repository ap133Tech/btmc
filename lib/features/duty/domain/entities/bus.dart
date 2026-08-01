// lib/features/duty/domain/entities/bus.dart

import 'package:equatable/equatable.dart';

/// A physical bus assigned to a duty (matches the API `bus` object).
class Bus extends Equatable {
  const Bus({
    required this.id,
    required this.busNumber,
    required this.registrationNumber,
    required this.vehicleType,
  });

  final int id;
  final String busNumber;
  final String registrationNumber;
  final String vehicleType;

  @override
  List<Object?> get props => [id, busNumber, registrationNumber, vehicleType];
}
