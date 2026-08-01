// lib/features/reports/presentation/bloc/reports_event.dart

part of 'reports_bloc.dart';

sealed class ReportsEvent extends Equatable {
  const ReportsEvent();

  @override
  List<Object?> get props => [];
}

class ReportsRequested extends ReportsEvent {
  const ReportsRequested({this.assignmentId});

  final int? assignmentId;

  @override
  List<Object?> get props => [assignmentId];
}
