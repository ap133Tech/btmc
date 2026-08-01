// lib/features/tickets/presentation/bloc/tickets_event.dart

part of 'tickets_bloc.dart';

sealed class TicketsEvent extends Equatable {
  const TicketsEvent();

  @override
  List<Object?> get props => [];
}

class TicketsRequested extends TicketsEvent {
  const TicketsRequested({this.assignmentId});

  final int? assignmentId;

  @override
  List<Object?> get props => [assignmentId];
}
