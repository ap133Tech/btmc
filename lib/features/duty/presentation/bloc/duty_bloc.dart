import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/domain/pagination_meta.dart';
import '../../domain/entities/assignment.dart';
import '../../domain/usecases/assignment_params.dart';
import '../../domain/usecases/get_assignments.dart';

part 'duty_event.dart';
part 'duty_state.dart';

@injectable
class DutyBloc extends Bloc<DutyEvent, DutyState> {
  DutyBloc(this._getAssignments) : super(const DutyState()) {
    on<DutyRequested>(_onRequested);
  }

  final GetAssignments _getAssignments;

  Future<void> _onRequested(
    DutyRequested event,
    Emitter<DutyState> emit,
  ) async {
    emit(
      state.copyWith(
        status: DutyStatusView.loading,
        currentParams: event.params,
      ),
    );
    final result = await _getAssignments(event.params);
    result.when(
      (paginated) => emit(
        state.copyWith(
          status: DutyStatusView.loaded,
          assignments: paginated.assignments,
          meta: paginated.meta,
          currentParams: event.params,
        ),
      ),
      (failure) => emit(
        state.copyWith(
          status: DutyStatusView.failure,
          errorMessage: failure.message,
          currentParams: event.params,
        ),
      ),
    );
  }
}
