import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../bloc/finance_bloc.dart';

class SubmitCashScreen extends StatelessWidget {
  const SubmitCashScreen({super.key, this.assignmentId});

  /// The duty this cash collection belongs to (passed as a route argument).
  final int? assignmentId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<FinanceBloc>(
      create: (_) => getIt<FinanceBloc>(),
      child: _SubmitCashView(assignmentId: assignmentId),
    );
  }
}

class _SubmitCashView extends StatefulWidget {
  const _SubmitCashView({this.assignmentId});

  final int? assignmentId;

  @override
  State<_SubmitCashView> createState() => _SubmitCashViewState();
}

class _SubmitCashViewState extends State<_SubmitCashView> {
  final _formKey = GlobalKey<FormState>();

  /// Common Indian note denominations -> count entered by the user.
  static const _denominationValues = [500, 200, 100, 50, 20, 10];
  final Map<int, TextEditingController> _controllers = {
    for (final d in _denominationValues) d: TextEditingController(),
  };

  double _total = 0;

  @override
  void initState() {
    super.initState();
    for (final c in _controllers.values) {
      c.addListener(_recalculate);
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _recalculate() {
    var total = 0.0;
    _controllers.forEach((denom, controller) {
      final count = int.tryParse(controller.text.trim()) ?? 0;
      total += denom * count;
    });
    setState(() => _total = total);
  }

  Map<String, int> _collectDenominations() {
    final result = <String, int>{};
    _controllers.forEach((denom, controller) {
      final count = int.tryParse(controller.text.trim()) ?? 0;
      if (count > 0) result['$denom'] = count;
    });
    return result;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_total <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter at least one denomination')),
      );
      return;
    }
    context.read<FinanceBloc>().add(
          CashSubmitted(
            assignmentId: widget.assignmentId ?? 0,
            amount: _total,
            denominations: _collectDenominations(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Submit Collected Cash')),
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Denomination breakdown',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  for (final denom in _denominationValues)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 80,
                            child: Text('₹ $denom'),
                          ),
                          Expanded(
                            child: TextFormField(
                              controller: _controllers[denom],
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Count',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const Divider(height: 32),
                  Text(
                    'Total: ₹ ${_total.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.end,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: state.isSubmitting ? null : _submit,
                      child: state.isSubmitting
                          ? const CircularProgressIndicator()
                          : const Text('Submit Cash'),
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
