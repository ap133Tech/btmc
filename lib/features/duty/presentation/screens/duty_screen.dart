import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../bloc/duty_bloc.dart';
import '../widgets/assignment_card.dart';

class DutyScreen extends StatelessWidget {
  const DutyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DutyBloc>(
      create: (_) => getIt<DutyBloc>()..add(const DutyRequested()),
      child: const _DutyView(),
    );
  }
}

class _DutyView extends StatelessWidget {
  const _DutyView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Duties')),
      body: BlocConsumer<DutyBloc, DutyState>(
        listenWhen: (p, c) =>
            c.status == DutyStatusView.failure && c.errorMessage != null,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage ?? 'Something went wrong')),
          );
        },
        builder: (context, state) {
          if (state.isLoading && state.assignments.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == DutyStatusView.failure &&
              state.assignments.isEmpty) {
            return _ErrorView(
              message: state.errorMessage ?? 'Failed to load duties',
              onRetry: () => context.read<DutyBloc>().add(const DutyRequested()),
            );
          }

          if (state.assignments.isEmpty) {
            return const _EmptyView();
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<DutyBloc>().add(const DutyRequested());
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: state.assignments.length,
              itemBuilder: (context, index) =>
                  AssignmentCard(assignment: state.assignments[index]),
            ),
          );
        },
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.event_busy, size: 48, color: Colors.grey),
          SizedBox(height: 12),
          Text('No duties assigned yet'),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(message, textAlign: TextAlign.center),
          ),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
