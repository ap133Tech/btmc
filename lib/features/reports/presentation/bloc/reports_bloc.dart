// lib/features/reports/presentation/bloc/reports_bloc.dart

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/daily_cash_report.dart';
import '../../domain/usecases/get_daily_cash_reports.dart';

part 'reports_event.dart';
part 'reports_state.dart';

@injectable
class ReportsBloc extends Bloc<ReportsEvent, ReportsState> {
  ReportsBloc(this._getDailyCashReports) : super(const ReportsState()) {
    on<ReportsRequested>(_onRequested);
  }

  final GetDailyCashReports _getDailyCashReports;

  Future<void> _onRequested(
    ReportsRequested event,
    Emitter<ReportsState> emit,
  ) async {
    emit(state.copyWith(status: ReportsStatus.loading));
    final result = await _getDailyCashReports(
      GetDailyCashReportsParams(assignmentId: event.assignmentId),
    );
    result.when(
      (reports) =>
          emit(state.copyWith(status: ReportsStatus.loaded, reports: reports)),
      (failure) => emit(
        state.copyWith(
          status: ReportsStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }
}
