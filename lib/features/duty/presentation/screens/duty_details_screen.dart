import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../../../../shared/widgets/brand_header.dart';
import '../../domain/entities/assignment.dart';
import '../../domain/entities/route_stop.dart';

class DutyDetailsScreen extends StatelessWidget {
  const DutyDetailsScreen({super.key, required this.assignment});

  final Assignment assignment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final stops = assignment.route.stops;
    final fares = assignment.route.routeFares;

    return Scaffold(
      body: Column(
        children: [
          BrandHeader(
            title: l10n.dutyTimeline,
            subtitle: assignment.route.name,
            showBack: true,
            onBack: () => getIt<AppNavigator>().pop(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildInfoCard(context, theme),
                if (assignment.cashCollection != null ||
                    assignment.expenses.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _buildFinanceSection(context, theme),
                ],
                if (fares.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _buildFaresCard(context, theme),
                ],
                const SizedBox(height: 24),
                Text(
                  l10n.stopListSchedule,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 16),
                if (stops.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Text(l10n.noStopsDefined),
                    ),
                  )
                else
                  ...stops.map((stop) {
                    final isFirst = stops.first == stop;
                    final isLast = stops.last == stop;
                    return _TimelineItem(
                      stop: stop,
                      isFirst: isFirst,
                      isLast: isLast,
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, ThemeData theme) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _InfoRow(
              icon: Icons.directions_bus,
              label: l10n.bus,
              value: assignment.bus.registrationNumber,
            ),
            const Divider(height: 24),
            _InfoRow(
              icon: Icons.event,
              label: l10n.date,
              value: assignment.date,
            ),
            const Divider(height: 24),
            _InfoRow(
              icon: Icons.route,
              label: l10n.distance,
              value: '${assignment.route.totalKm} ${l10n.totalKm}',
            ),
            if (assignment.driverName != null) ...[
              const Divider(height: 24),
              _InfoRow(
                icon: Icons.person,
                label: l10n.driver,
                value: assignment.driverName!,
              ),
            ],
            if (assignment.conductorName != null) ...[
              const Divider(height: 24),
              _InfoRow(
                icon: Icons.person_outline,
                label: l10n.conductor,
                value: assignment.conductorName!,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFinanceSection(BuildContext context, ThemeData theme) {
    final l10n = context.l10n;
    final cash = assignment.cashCollection;
    final expenses = assignment.expenses;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.financeSubmissions,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (cash != null) ...[
              Row(
                children: [
                  const Icon(Icons.payments_outlined, color: Colors.green),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${l10n.cashCollectionLabel}: ₹${cash.amount.toStringAsFixed(0)}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (cash.status != null)
                    Chip(
                      label: Text(
                        cash.status!.toUpperCase(),
                        style: const TextStyle(fontSize: 10),
                      ),
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
              if (expenses.isNotEmpty) const Divider(height: 16),
            ],
            if (expenses.isNotEmpty) ...[
              Text(
                '${l10n.expensesLabel} (${expenses.length})',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              ...expenses.map((e) {
                final type =
                    e.expenseTypeName ?? '${l10n.expense} #${e.expenseTypeId}';
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(type, style: const TextStyle(color: Colors.grey)),
                      Text(
                        '₹${e.amount.toStringAsFixed(0)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFaresCard(BuildContext context, ThemeData theme) {
    final l10n = context.l10n;
    final fares = assignment.route.routeFares;
    final stops = assignment.route.stops;

    String getStopName(int id) {
      final match = stops.where((s) => s.id == id);
      if (match.isNotEmpty) return match.first.stopName;
      return 'Stop #$id';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.routeFares,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...fares.map((f) {
              final fromName = getStopName(f.fromStopId);
              final toName = getStopName(f.toStopId);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    const Icon(
                      Icons.confirmation_number_outlined,
                      size: 16,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '$fromName → $toName',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      '₹${f.fareInr.toStringAsFixed(0)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(color: Colors.grey)),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ],
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.stop,
    required this.isFirst,
    required this.isLast,
  });

  final RouteStop stop;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final primary = theme.colorScheme.primary;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                if (!isFirst)
                  Expanded(
                    child: VerticalDivider(
                      thickness: 2,
                      color: primary.withValues(alpha: 0.2),
                    ),
                  ),
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: isFirst || isLast ? primary : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(color: primary, width: 2),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: VerticalDivider(
                      thickness: 2,
                      color: primary.withValues(alpha: 0.2),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stop.stopName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: isFirst || isLast
                          ? FontWeight.bold
                          : FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${l10n.sequence}: ${stop.sequenceOrder} • ${stop.distanceFromStart} km',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
