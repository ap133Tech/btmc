// lib/features/duty/data/models/bus_model.dart

import '../../domain/entities/bus.dart';

class BusModel extends Bus {
  const BusModel({
    required super.id,
    required super.busNumber,
    required super.registrationNumber,
    required super.vehicleType,
  });

  factory BusModel.fromJson(Map<String, dynamic> json) {
    return BusModel(
      id: json['id'] as int,
      busNumber: json['bus_number'] as String,
      registrationNumber: json['registration_number'] as String,
      vehicleType: json['vehicle_type'] as String,
    );
  }
}
