import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../domain/entities/daily_cash_report.dart';
import '../bloc/reports_bloc.dart';

class DailyCashReportsScreen extends StatelessWidget {
  const DailyCashReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ReportsBloc>(
      create: (_) => getIt<ReportsBloc>()..add(const ReportsRequested()),
      child: const _ReportsView(),
    );
  }
}

class _ReportsView extends StatelessWidget {
  const _ReportsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daily Cash Reports')),
      body: BlocConsumer<ReportsBloc, ReportsState>(
        listenWhen: (p, c) =>
            c.status == ReportsStatus.failure && c.errorMessage != null,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage ?? 'Something went wrong')),
          );
        },
        builder: (context, state) {
          if (state.isLoading && state.reports.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.reports.isEmpty) {
            return const Center(child: Text('No cash reports yet'));
          }
          return RefreshIndicator(
            onRefresh: () async =>
                context.read<ReportsBloc>().add(const ReportsRequested()),
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: state.reports.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) =>
                  _ReportCard(report: state.reports[index]),
            ),
          );
        },
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.report});

  final DailyCashReport report;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Assignment #${report.assignmentId}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(report.createdAt.split('T').first),
              ],
            ),
            const Divider(),
            _AmountRow(label: 'Collection', value: report.totalCollection),
            _AmountRow(label: 'Expense', value: report.totalExpense),
            _AmountRow(
              label: 'Net Deposited',
              value: report.netCashDeposited,
              highlight: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final double value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
      color: highlight ? Colors.green.shade700 : null,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text('₹ ${value.toStringAsFixed(2)}', style: style),
        ],
      ),
    );
  }
}
