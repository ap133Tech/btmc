import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../domain/entities/ticket_issuance.dart';
import '../bloc/tickets_bloc.dart';

class TicketIssuancesScreen extends StatelessWidget {
  const TicketIssuancesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TicketsBloc>(
      create: (_) => getIt<TicketsBloc>()..add(const TicketsRequested()),
      child: const _TicketsView(),
    );
  }
}

class _TicketsView extends StatelessWidget {
  const _TicketsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ticket Issuances')),
      body: BlocConsumer<TicketsBloc, TicketsState>(
        listenWhen: (p, c) =>
            c.status == TicketsStatus.failure && c.errorMessage != null,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage ?? 'Something went wrong')),
          );
        },
        builder: (context, state) {
          if (state.isLoading && state.issuances.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.issuances.isEmpty) {
            return const Center(child: Text('No ticket books issued'));
          }
          return RefreshIndicator(
            onRefresh: () async =>
                context.read<TicketsBloc>().add(const TicketsRequested()),
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: state.issuances.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) =>
                  _IssuanceCard(issuance: state.issuances[index]),
            ),
          );
        },
      ),
    );
  }
}

class _IssuanceCard extends StatelessWidget {
  const _IssuanceCard({required this.issuance});

  final TicketIssuance issuance;

  @override
  Widget build(BuildContext context) {
    final book = issuance.ticketBook;
    return Card(
      child: ListTile(
        leading: const Icon(Icons.confirmation_number),
        title: Text('Book ${book.bookNumber}'),
        subtitle: Text(
          'Serials ${book.startSerial}–${book.endSerial} '
          '(${book.ticketCount} tickets)\n'
          'Assignment #${issuance.assignmentId} • '
          '${issuance.issuedAt.split('T').first}',
        ),
        isThreeLine: true,
      ),
    );
  }
}
