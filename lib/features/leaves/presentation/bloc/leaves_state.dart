// lib/features/leaves/presentation/bloc/leaves_state.dart

part of 'leaves_bloc.dart';

enum LeavesStatus { initial, loading, loaded, submitting, submitted, failure }

class LeavesState extends Equatable {
  const LeavesState({
    this.status = LeavesStatus.initial,
    this.leaves = const [],
    this.errorMessage,
  });

  final LeavesStatus status;
  final List<LeaveRequest> leaves;
  final String? errorMessage;

  bool get isLoading => status == LeavesStatus.loading;
  bool get isSubmitting => status == LeavesStatus.submitting;

  LeavesState copyWith({
    LeavesStatus? status,
    List<LeaveRequest>? leaves,
    String? errorMessage,
  }) {
    return LeavesState(
      status: status ?? this.status,
      leaves: leaves ?? this.leaves,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, leaves, errorMessage];
}
