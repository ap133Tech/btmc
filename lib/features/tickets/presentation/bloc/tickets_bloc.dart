// lib/features/tickets/presentation/bloc/tickets_bloc.dart

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/ticket_issuance.dart';
import '../../domain/usecases/get_ticket_issuances.dart';

part 'tickets_event.dart';
part 'tickets_state.dart';

@injectable
class TicketsBloc extends Bloc<TicketsEvent, TicketsState> {
  TicketsBloc(this._getTicketIssuances) : super(const TicketsState()) {
    on<TicketsRequested>(_onRequested);
  }

  final GetTicketIssuances _getTicketIssuances;

  Future<void> _onRequested(
    TicketsRequested event,
    Emitter<TicketsState> emit,
  ) async {
    emit(state.copyWith(status: TicketsStatus.loading));
    final result = await _getTicketIssuances(
      GetTicketIssuancesParams(assignmentId: event.assignmentId),
    );
    result.when(
      (issuances) => emit(
        state.copyWith(status: TicketsStatus.loaded, issuances: issuances),
      ),
      (failure) => emit(
        state.copyWith(
          status: TicketsStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }
}
