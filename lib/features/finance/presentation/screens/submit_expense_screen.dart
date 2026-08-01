import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../../domain/entities/expense_type.dart';
import '../bloc/finance_bloc.dart';

class SubmitExpenseScreen extends StatelessWidget {
  const SubmitExpenseScreen({super.key, this.assignmentId});

  /// The duty this expense belongs to (passed as a route argument).
  final int? assignmentId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<FinanceBloc>(
      create: (_) =>
          getIt<FinanceBloc>()..add(const ExpenseTypesRequested()),
      child: _SubmitExpenseView(assignmentId: assignmentId),
    );
  }
}

class _SubmitExpenseView extends StatefulWidget {
  const _SubmitExpenseView({this.assignmentId});

  final int? assignmentId;

  @override
  State<_SubmitExpenseView> createState() => _SubmitExpenseViewState();
}

class _SubmitExpenseViewState extends State<_SubmitExpenseView> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  ExpenseType? _selectedType;

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedType == null) return;
    context.read<FinanceBloc>().add(
          ExpenseSubmitted(
            assignmentId: widget.assignmentId ?? 0,
            expenseTypeId: _selectedType!.id,
            amount: double.parse(_amountController.text.trim()),
            description: _descriptionController.text.trim().isEmpty
                ? null
                : _descriptionController.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Submit Expense')),
      body: BlocConsumer<FinanceBloc, FinanceState>(
        listener: (context, state) {
          if (state.status == FinanceStatus.success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.successMessage ?? 'Submitted')),
            );
            getIt<AppNavigator>().pop();
          } else if (state.status == FinanceStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage ?? 'Submission failed')),
            );
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  DropdownButtonFormField<ExpenseType>(
                    initialValue: _selectedType,
                    decoration: const InputDecoration(
                      labelText: 'Expense Type',
                      border: OutlineInputBorder(),
                    ),
                    items: state.expenseTypes
                        .map(
                          (type) => DropdownMenuItem(
                            value: type,
                            child: Text(type.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _selectedType = value),
                    validator: (v) => v == null ? 'Select a type' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _amountController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      prefixText: '₹ ',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final amount = double.tryParse(v?.trim() ?? '');
                      if (amount == null || amount < 0) {
                        return 'Enter a valid amount';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Description (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: state.isSubmitting ? null : _submit,
                      child: state.isSubmitting
                          ? const CircularProgressIndicator()
                          : const Text('Submit Expense'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
