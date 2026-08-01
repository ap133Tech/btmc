// lib/features/duty/presentation/bloc/duty_state.dart

part of 'duty_bloc.dart';

enum DutyStatusView { initial, loading, loaded, failure }

class DutyState extends Equatable {
  const DutyState({
    this.status = DutyStatusView.initial,
    this.assignments = const [],
    this.errorMessage,
  });

  final DutyStatusView status;
  final List<Assignment> assignments;
  final String? errorMessage;

  bool get isLoading => status == DutyStatusView.loading;

  DutyState copyWith({
    DutyStatusView? status,
    List<Assignment>? assignments,
    String? errorMessage,
  }) {
    return DutyState(
      status: status ?? this.status,
      assignments: assignments ?? this.assignments,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, assignments, errorMessage];
}
