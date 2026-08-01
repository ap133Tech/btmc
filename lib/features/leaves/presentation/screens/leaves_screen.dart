import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../domain/entities/leave_request.dart';
import '../bloc/leaves_bloc.dart';

class LeavesScreen extends StatelessWidget {
  const LeavesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LeavesBloc>(
      create: (_) => getIt<LeavesBloc>()..add(const LeavesRequested()),
      child: const _LeavesView(),
    );
  }
}

class _LeavesView extends StatelessWidget {
  const _LeavesView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Leaves')),
      body: BlocConsumer<LeavesBloc, LeavesState>(
        listenWhen: (p, c) =>
            c.status == LeavesStatus.failure && c.errorMessage != null,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage ?? 'Something went wrong')),
          );
        },
        builder: (context, state) {
          if (state.isLoading && state.leaves.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.leaves.isEmpty) {
            return const Center(child: Text('No leave requests yet'));
          }
          return RefreshIndicator(
            onRefresh: () async =>
                context.read<LeavesBloc>().add(const LeavesRequested()),
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: state.leaves.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) =>
                  _LeaveTile(leave: state.leaves[index]),
            ),
          );
        },
      ),
    );
  }
}

class _LeaveTile extends StatelessWidget {
  const _LeaveTile({required this.leave});

  final LeaveRequest leave;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (leave.status) {
      LeaveStatus.pending => ('Pending', Colors.orange),
      LeaveStatus.approved => ('Approved', Colors.green),
      LeaveStatus.rejected => ('Rejected', Colors.red),
      LeaveStatus.unknown => ('Unknown', Colors.grey),
    };

    return Card(
      child: ListTile(
        leading: Icon(
          leave.isEmergency ? Icons.priority_high : Icons.beach_access,
          color: leave.isEmergency ? Colors.red : null,
        ),
        title: Text('${leave.startDate} → ${leave.endDate}'),
        subtitle: Text(leave.reason),
        trailing: Chip(
          label: Text(label, style: TextStyle(color: color, fontSize: 12)),
          backgroundColor: color.withValues(alpha: 0.15),
          side: BorderSide.none,
        ),
      ),
    );
  }
}
