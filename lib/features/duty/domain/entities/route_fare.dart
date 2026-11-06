import 'package:equatable/equatable.dart';

/// Represents the fare between two stops on a route.
class RouteFare extends Equatable {
  const RouteFare({
    required this.id,
    required this.fromStopId,
    required this.toStopId,
    required this.farePaise,
  });

  final int id;
  final int fromStopId;
  final int toStopId;
  final int farePaise;

  /// Returns the fare in INR rupees.
  double get fareInr => farePaise / 100;

  @override
  List<Object?> get props => [id, fromStopId, toStopId, farePaise];
}
