// lib/features/reports/presentation/bloc/reports_state.dart

part of 'reports_bloc.dart';

enum ReportsStatus { initial, loading, loaded, failure }

class ReportsState extends Equatable {
  const ReportsState({
    this.status = ReportsStatus.initial,
    this.reports = const [],
    this.errorMessage,
  });

  final ReportsStatus status;
  final List<DailyCashReport> reports;
  final String? errorMessage;

  bool get isLoading => status == ReportsStatus.loading;

  ReportsState copyWith({
    ReportsStatus? status,
    List<DailyCashReport>? reports,
    String? errorMessage,
  }) {
    return ReportsState(
      status: status ?? this.status,
      reports: reports ?? this.reports,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, reports, errorMessage];
}
