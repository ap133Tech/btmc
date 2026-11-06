import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/domain/denomination.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../../../../shared/widgets/brand_header.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../duty/domain/entities/assignment.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../bloc/finance_bloc.dart';

class SubmitCashScreen extends StatelessWidget {
  const SubmitCashScreen({super.key, this.assignmentId, this.assignment});

  final int? assignmentId;
  final Assignment? assignment;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isConductor = context.select<AuthBloc, bool>(
      (bloc) => bloc.state.isConductor,
    );

    if (!isConductor) {
      return Scaffold(
        body: Center(
          child: EmptyStateView(
            icon: Icons.lock_outline,
            message: l10n.accessDenied,
            description: l10n.onlyConductorsAccessCashBox,
          ),
        ),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<FinanceBloc>(create: (_) => getIt<FinanceBloc>()),
        BlocProvider<ProfileBloc>(
          create: (_) => getIt<ProfileBloc>()..add(const ProfileRequested()),
        ),
      ],
      child: _SubmitCashView(
        assignmentId: assignment?.id ?? assignmentId,
        assignment: assignment,
      ),
    );
  }
}

class _SubmitCashView extends StatefulWidget {
  const _SubmitCashView({this.assignmentId, this.assignment});

  final int? assignmentId;
  final Assignment? assignment;

  @override
  State<_SubmitCashView> createState() => _SubmitCashViewState();
}

class _SubmitCashViewState extends State<_SubmitCashView> {
  final _formKey = GlobalKey<FormState>();

  static const _denominationValues = [50, 100, 200, 500, 2000];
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
    _prefillFromCashCollection();
  }

  void _prefillFromCashCollection() {
    final cash = widget.assignment?.cashCollection;
    if (cash != null && cash.denominations.isNotEmpty) {
      for (final denom in cash.denominations) {
        if (_controllers.containsKey(denom.denomination)) {
          _controllers[denom.denomination]!.text = denom.count.toString();
        }
      }
      _recalculate();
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

  List<Denomination> _collectDenominations() {
    final result = <Denomination>[];
    _controllers.forEach((denom, controller) {
      final count = int.tryParse(controller.text.trim()) ?? 0;
      if (count > 0) {
        result.add(Denomination(denomination: denom, count: count));
      }
    });
    return result;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_total <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.enterAtLeastOneDenomination)),
      );
      return;
    }

    final cashId = widget.assignment?.cashCollection?.id;
    if (cashId != null) {
      context.read<FinanceBloc>().add(
        CashUpdated(
          id: cashId,
          amount: _total,
          denominations: _collectDenominations(),
        ),
      );
    } else {
      context.read<FinanceBloc>().add(
        CashSubmitted(
          assignmentId: widget.assignment?.id ?? widget.assignmentId ?? 0,
          amount: _total,
          denominations: _collectDenominations(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;

    final textPrimary = isDark ? Colors.white : theme.colorScheme.onSurface;

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BrandHeader(
            title: l10n.cashBox,
            subtitle: l10n.recordDailyCashDeposit,
            showBack: true,
            onBack: () => getIt<AppNavigator>().pop(true),
          ),
          Expanded(
            child: BlocConsumer<FinanceBloc, FinanceState>(
              listener: (context, state) {
                if (state.status == FinanceStatus.success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.successMessage ?? l10n.submitted),
                    ),
                  );
                  Future.delayed(const Duration(milliseconds: 600), () {
                    if (context.mounted) {
                      getIt<AppNavigator>().pop(true);
                    }
                  });
                } else if (state.status == FinanceStatus.failure) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        state.errorMessage ?? l10n.submissionFailed,
                      ),
                    ),
                  );
                }
              },
              builder: (context, state) {
                return Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        l10n.cashCollections,
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildLoggingCard(context, theme, isDark),
                      const SizedBox(height: 16),
                      _buildTotalCard(context, theme, isDark),
                      if (state.status == FinanceStatus.failure &&
                          state.errorMessage != null) ...[
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.errorContainer.withValues(
                              alpha: 0.7,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: theme.colorScheme.error),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: theme.colorScheme.error,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  state.errorMessage!,
                                  style: TextStyle(
                                    color: theme.colorScheme.onErrorContainer,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      _buildSubmitButton(context, state.isSubmitting),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoggingCard(BuildContext context, ThemeData theme, bool isDark) {
    final l10n = context.l10n;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1E293B).withValues(alpha: 0.5)
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : theme.colorScheme.outline.withValues(alpha: 0.1),
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.denominationLogging,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    l10n.systemLabel,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'CON_C_DEP',
                  style: TextStyle(color: Colors.green, fontSize: 10),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Colors.white24),
          const SizedBox(height: 8),
          for (final denom in _denominationValues)
            _buildDenomRow(denom, isDark),
        ],
      ),
    );
  }

  Widget _buildDenomRow(int denom, bool isDark) {
    final count = int.tryParse(_controllers[denom]?.text ?? '') ?? 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                '₹$denom',
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const Spacer(),
              const Text('×', style: TextStyle(color: Colors.grey)),
              const SizedBox(width: 20),
              Container(
                width: 80,
                height: 36,
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.black.withValues(alpha: 0.2)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isDark ? Colors.white10 : Colors.black12,
                  ),
                ),
                child: TextField(
                  controller: _controllers[denom],
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: isDark ? Colors.white : Colors.black),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              const Text('=', style: TextStyle(color: Colors.grey)),
              const SizedBox(width: 10),
              SizedBox(
                width: 60,
                child: Text(
                  '₹${denom * count}',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(color: Colors.white10, height: 1),
        ],
      ),
    );
  }

  Widget _buildTotalCard(BuildContext context, ThemeData theme, bool isDark) {
    final l10n = context.l10n;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? Colors.transparent : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white24
              : theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            l10n.grandTotalSum,
            style: const TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          Text(
            '₹${_total.toInt()}',
            style: const TextStyle(
              color: Color(0xFF10B981),
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(BuildContext context, bool isLoading) {
    final l10n = context.l10n;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF16A34A),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.attach_money, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    l10n.recordDepositEntry,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
