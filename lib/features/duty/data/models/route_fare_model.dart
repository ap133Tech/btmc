import '../../domain/entities/route_fare.dart';

class RouteFareModel extends RouteFare {
  const RouteFareModel({
    required super.id,
    required super.fromStopId,
    required super.toStopId,
    required super.farePaise,
  });

  factory RouteFareModel.fromJson(Map<String, dynamic> json) {
    return RouteFareModel(
      id: json['id'] as int,
      fromStopId: json['from_stop_id'] as int,
      toStopId: json['to_stop_id'] as int,
      farePaise: (json['fare_paise'] ?? json['fare'] ?? 0) as int,
    );
  }
}
