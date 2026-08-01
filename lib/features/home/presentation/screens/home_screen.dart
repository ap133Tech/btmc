import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/navigation/app_routes.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final navigator = getIt<AppNavigator>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () => navigator.push(AppRoutes.notifications),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            // Dispatch logout; AuthGate routes back to login on unauthenticated.
            onPressed: () =>
                context.read<AuthBloc>().add(const AuthLoggedOut()),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Welcome to BTMS Mobile System',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _HomeTile(
            icon: Icons.receipt_long,
            label: 'Submit Expense',
            onTap: () => navigator.push(AppRoutes.submitExpense),
          ),
          _HomeTile(
            icon: Icons.payments,
            label: 'Submit Cash',
            onTap: () => navigator.push(AppRoutes.submitCash),
          ),
          _HomeTile(
            icon: Icons.summarize,
            label: 'Daily Cash Reports',
            onTap: () => navigator.push(AppRoutes.dailyCashReports),
          ),
          _HomeTile(
            icon: Icons.confirmation_number,
            label: 'Ticket Issuances',
            onTap: () => navigator.push(AppRoutes.ticketIssuances),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => navigator.push(AppRoutes.submitExpense),
        child: const Icon(Icons.receipt_long),
      ),
    );
  }
}

class _HomeTile extends StatelessWidget {
  const _HomeTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
