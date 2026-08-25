// lib/features/leaves/presentation/bloc/leaves_bloc.dart

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/leave_request.dart';
import '../../domain/usecases/apply_leave.dart';
import '../../domain/usecases/get_leaves.dart';

part 'leaves_event.dart';
part 'leaves_state.dart';

@injectable
class LeavesBloc extends Bloc<LeavesEvent, LeavesState> {
  LeavesBloc(this._getLeaves, this._applyLeave) : super(const LeavesState()) {
    on<LeavesRequested>(_onRequested);
    on<LeaveApplied>(_onApplied);
    on<LeavesStatusReset>(_onStatusReset);
  }

  final GetLeaves _getLeaves;
  final ApplyLeave _applyLeave;

  void _onStatusReset(LeavesStatusReset event, Emitter<LeavesState> emit) {
    emit(state.copyWith(status: LeavesStatus.loaded, errorMessage: null));
  }

  Future<void> _onRequested(
    LeavesRequested event,
    Emitter<LeavesState> emit,
  ) async {
    emit(state.copyWith(status: LeavesStatus.loading));
    final result = await _getLeaves(const NoParams());
    result.when(
      (leaves) =>
          emit(state.copyWith(status: LeavesStatus.loaded, leaves: leaves)),
      (failure) => emit(
        state.copyWith(
          status: LeavesStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }

  Future<void> _onApplied(LeaveApplied event, Emitter<LeavesState> emit) async {
    emit(state.copyWith(status: LeavesStatus.submitting));
    final result = await _applyLeave(
      ApplyLeaveParams(
        startDate: event.startDate,
        endDate: event.endDate,
        reason: event.reason,
        isEmergency: event.isEmergency,
        description: event.description,
        documentPaths: event.documentPaths,
      ),
    );
    result.when(
      (leave) => emit(
        state.copyWith(
          status: LeavesStatus.submitted,
          leaves: [leave, ...state.leaves],
        ),
      ),
      (failure) => emit(
        state.copyWith(
          status: LeavesStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }
}
