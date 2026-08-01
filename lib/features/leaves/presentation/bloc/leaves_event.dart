// lib/features/leaves/presentation/bloc/leaves_event.dart

part of 'leaves_bloc.dart';

sealed class LeavesEvent extends Equatable {
  const LeavesEvent();

  @override
  List<Object?> get props => [];
}

/// Load (or refresh) the list of leave requests.
class LeavesRequested extends LeavesEvent {
  const LeavesRequested();
}

/// Apply for a new leave.
class LeaveApplied extends LeavesEvent {
  const LeaveApplied({
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.isEmergency,
    this.documentPath,
  });

  final String startDate;
  final String endDate;
  final String reason;
  final bool isEmergency;
  final String? documentPath;

  @override
  List<Object?> get props =>
      [startDate, endDate, reason, isEmergency, documentPath];
}
