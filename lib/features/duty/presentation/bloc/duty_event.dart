// lib/features/duty/presentation/bloc/duty_event.dart

part of 'duty_bloc.dart';

sealed class DutyEvent extends Equatable {
  const DutyEvent();

  @override
  List<Object?> get props => [];
}

/// Load (or refresh) the list of duty assignments.
class DutyRequested extends DutyEvent {
  const DutyRequested({this.params = const AssignmentParams()});

  final AssignmentParams params;

  @override
  List<Object?> get props => [params];
}
