part of 'duty_bloc.dart';

enum DutyStatusView { initial, loading, loaded, failure }

class DutyState extends Equatable {
  const DutyState({
    this.status = DutyStatusView.initial,
    this.assignments = const [],
    this.meta,
    this.errorMessage,
    this.currentParams = const AssignmentParams(scope: 'upcoming'),
  });

  final DutyStatusView status;
  final List<Assignment> assignments;
  final PaginationMeta? meta;
  final String? errorMessage;
  final AssignmentParams currentParams;

  bool get isLoading => status == DutyStatusView.loading;

  DutyState copyWith({
    DutyStatusView? status,
    List<Assignment>? assignments,
    PaginationMeta? meta,
    String? errorMessage,
    AssignmentParams? currentParams,
  }) {
    return DutyState(
      status: status ?? this.status,
      assignments: assignments ?? this.assignments,
      meta: meta ?? this.meta,
      errorMessage: errorMessage,
      currentParams: currentParams ?? this.currentParams,
    );
  }

  @override
  List<Object?> get props => [
    status,
    assignments,
    meta,
    errorMessage,
    currentParams,
  ];
}
