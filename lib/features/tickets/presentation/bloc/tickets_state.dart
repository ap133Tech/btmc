// lib/features/tickets/presentation/bloc/tickets_state.dart

part of 'tickets_bloc.dart';

enum TicketsStatus { initial, loading, loaded, failure }

class TicketsState extends Equatable {
  const TicketsState({
    this.status = TicketsStatus.initial,
    this.issuances = const [],
    this.errorMessage,
  });

  final TicketsStatus status;
  final List<TicketIssuance> issuances;
  final String? errorMessage;

  bool get isLoading => status == TicketsStatus.loading;

  TicketsState copyWith({
    TicketsStatus? status,
    List<TicketIssuance>? issuances,
    String? errorMessage,
  }) {
    return TicketsState(
      status: status ?? this.status,
      issuances: issuances ?? this.issuances,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, issuances, errorMessage];
}
