import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/brand_header.dart';
import '../../../../shared/widgets/state_views.dart';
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
    final l10n = context.l10n;

    return Scaffold(
      body: Column(
        children: [
          BrandHeader(
            title: l10n.dailyCashReports,
            subtitle: l10n.collectionDepositSummary,
            showBack: true,
            onBack: () => getIt<AppNavigator>().pop(),
          ),
          Expanded(
            child: BlocConsumer<ReportsBloc, ReportsState>(
              listenWhen: (p, c) =>
                  c.status == ReportsStatus.failure && c.errorMessage != null,
              listener: (context, state) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      state.errorMessage ?? l10n.somethingWentWrong,
                    ),
                  ),
                );
              },
              builder: (context, state) {
                if (state.isLoading && state.reports.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.reports.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.summarize_outlined,
                    message: l10n.noCashReportsYet,
                    description: l10n.submittedCashReportsAppearHere,
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async =>
                      context.read<ReportsBloc>().add(const ReportsRequested()),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.reports.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) =>
                        _ReportCard(report: state.reports[index]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.report});

  final DailyCashReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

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
                  report.assignmentId != null
                      ? '${l10n.todaysAssignment} #${report.assignmentId}'
                      : l10n.dailyReport,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  (report.reportDate ?? report.createdAt)
                      .split('T')
                      .first
                      .split(' ')
                      .first,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            if (report.busesOperated != null) ...[
              _AmountRow(
                label: l10n.busesOperated,
                value: report.busesOperated!.toDouble(),
                isCurrency: false,
              ),
              const SizedBox(height: 6),
            ],
            _AmountRow(
              label: l10n.grossCollection,
              value: report.totalCollection,
            ),
            const SizedBox(height: 6),
            _AmountRow(label: l10n.totalExpenses, value: report.totalExpense),
            if (report.srtTax != null) ...[
              const SizedBox(height: 6),
              _AmountRow(label: l10n.srtTax, value: report.srtTax!),
            ],
            const Divider(height: 24),
            _AmountRow(
              label: l10n.netBalance,
              value: report.netCash,
              highlight: true,
            ),
            if (report.denominations.isNotEmpty) ...[
              const Divider(height: 32),
              Text(
                l10n.denominationBreakdown,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: report.denominations.map((d) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant.withValues(
                          alpha: 0.3,
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '₹${d.denomination}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text('x ${d.count}', style: theme.textTheme.bodySmall),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
            if (report.denominationMismatch) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 16,
                    color: AppColors.warning,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    l10n.denominationMismatch,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.warning,
                    ),
                  ),
                ],
              ),
            ],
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
    this.isCurrency = true,
  });

  final String label;
  final double value;
  final bool highlight;
  final bool isCurrency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyLarge?.copyWith(
      fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
      color: highlight
          ? AppColors.success
          : theme.colorScheme.onSurface.withValues(alpha: 0.8),
    );

    final displayValue = isCurrency
        ? '₹ ${value.toStringAsFixed(2)}'
        : value.toInt().toString();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(displayValue, style: style),
      ],
    );
  }
}
