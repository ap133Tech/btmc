import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/navigation/app_routes.dart';
import '../../../../shared/widgets/status_pill.dart';
import '../../domain/entities/assignment.dart';
import '../../domain/entities/route_stop.dart';
import '../bloc/duty_bloc.dart';

enum AssignmentCardMode { upcoming, completed, past }

/// Displays a single duty assignment with its route, bus, crew and status.
/// Supports 3 card modes based on the active duty tab:
/// - [upcoming]: No submit buttons.
/// - [completed]: Cash & Expense submit/edit buttons.
/// - [past]: Edit Cash & Edit Expense buttons.
class AssignmentCard extends StatefulWidget {
  const AssignmentCard({
    super.key,
    required this.assignment,
    this.mode = AssignmentCardMode.completed,
  });

  final Assignment assignment;
  final AssignmentCardMode mode;

  @override
  State<AssignmentCard> createState() => _AssignmentCardState();
}

class _AssignmentCardState extends State<AssignmentCard> {
  bool _isExpanded = false;

  Future<void> _navigateToExpense(
    BuildContext context,
    Assignment assignment,
  ) async {
    final l10n = context.l10n;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    try {
      final assignDate = DateTime.parse(assignment.date);
      if (assignDate.isAfter(today)) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.expenseDateWarning)));
        return;
      }
    } catch (_) {}

    final result = await getIt<AppNavigator>().push(
      AppRoutes.submitExpense,
      arguments: assignment,
    );
    if (context.mounted && (result == true || result == null)) {
      try {
        final dutyBloc = context.read<DutyBloc>();
        dutyBloc.add(DutyRequested(params: dutyBloc.state.currentParams));
      } catch (_) {}
    }
  }

  Future<void> _navigateToCash(
    BuildContext context,
    Assignment assignment,
  ) async {
    final result = await getIt<AppNavigator>().push(
      AppRoutes.submitCash,
      arguments: assignment,
    );
    if (context.mounted && (result == true || result == null)) {
      try {
        final dutyBloc = context.read<DutyBloc>();
        dutyBloc.add(DutyRequested(params: dutyBloc.state.currentParams));
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final assignment = widget.assignment;

    final showRouteSubtitle =
        assignment.route.startLocation != 'N/A' ||
        assignment.route.endLocation != 'N/A';

    final busInfo = assignment.bus.busNumber == 'N/A'
        ? assignment.bus.registrationNumber
        : '${assignment.bus.busNumber} (${assignment.bus.registrationNumber})';

    final displayDate = assignment.date.isEmpty
        ? l10n.dateTbd
        : assignment.date;

    final showKm =
        assignment.route.totalKm != '0' && assignment.route.totalKm != 'N/A';

    final hasStops = assignment.route.stops.isNotEmpty;

    final hasCash =
        assignment.hasCashSubmitted || assignment.cashCollection != null;
    final hasExpenses =
        assignment.hasExpensesSubmitted || assignment.expenses.isNotEmpty;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        assignment.route.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    _StatusChip(status: assignment.status),
                  ],
                ),
                if (showRouteSubtitle) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${assignment.route.startLocation} → ${assignment.route.endLocation}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                _InfoRow(icon: Icons.directions_bus, text: busInfo),
                _InfoRow(icon: Icons.event, text: displayDate),
                if (showKm)
                  _InfoRow(
                    icon: Icons.route,
                    text: '${assignment.route.totalKm} km',
                  ),
                if (assignment.driverName != null)
                  _InfoRow(
                    icon: Icons.person,
                    text: '${l10n.driver}: ${assignment.driverName}',
                  ),
                if (assignment.conductorName != null)
                  _InfoRow(
                    icon: Icons.person_outline,
                    text: '${l10n.conductor}: ${assignment.conductorName}',
                  ),

                // Financial submission summary pill
                if (hasCash || hasExpenses) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (hasCash && assignment.cashCollection != null)
                          Row(
                            children: [
                              const Icon(
                                Icons.payments_outlined,
                                size: 14,
                                color: Colors.green,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${l10n.cashCollectionLabel}: ₹${assignment.cashCollection!.amount.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (assignment.cashCollection!.status !=
                                  null) ...[
                                const Spacer(),
                                Text(
                                  assignment.cashCollection!.status!
                                      .toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color:
                                        assignment.cashCollection!.status ==
                                            'verified'
                                        ? Colors.green
                                        : Colors.orange,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        if (hasCash && hasExpenses) const SizedBox(height: 4),
                        if (hasExpenses)
                          Row(
                            children: [
                              const Icon(
                                Icons.receipt_long_outlined,
                                size: 14,
                                color: Colors.indigo,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${l10n.expensesLabel}: ₹${assignment.expenses.fold(0.0, (sum, e) => sum + e.amount).toStringAsFixed(0)} (${assignment.expenses.length} ${assignment.expenses.length > 1 ? l10n.items : l10n.item})',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],

                // Render action buttons according to active card mode
                if (widget.mode == AssignmentCardMode.completed ||
                    widget.mode == AssignmentCardMode.past) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _navigateToCash(context, assignment),
                          icon: Icon(
                            hasCash ? Icons.edit : Icons.attach_money,
                            size: 18,
                          ),
                          label: Text(
                            hasCash ? l10n.editCash : l10n.submitCash,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child:
                            widget.mode == AssignmentCardMode.completed &&
                                !hasExpenses
                            ? ElevatedButton.icon(
                                onPressed: () =>
                                    _navigateToExpense(context, assignment),
                                icon: const Icon(
                                  Icons.add_circle_outline,
                                  size: 18,
                                ),
                                label: Text(
                                  l10n.submitExpense,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              )
                            : OutlinedButton.icon(
                                onPressed: () =>
                                    _navigateToExpense(context, assignment),
                                icon: Icon(
                                  hasExpenses
                                      ? Icons.edit_note
                                      : Icons.add_circle_outline,
                                  size: 18,
                                ),
                                label: Text(
                                  hasExpenses
                                      ? l10n.editExpense
                                      : l10n.submitExpense,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (hasStops) ...[
            const Divider(height: 1),
            InkWell(
              onTap: () => setState(() => _isExpanded = !_isExpanded),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Icon(
                      _isExpanded ? Icons.expand_less : Icons.expand_more,
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _isExpanded ? l10n.hideRouteStops : l10n.viewRouteStops,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${assignment.route.stops.length} ${l10n.stops}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_isExpanded) _StopsList(stops: assignment.route.stops),
          ],
        ],
      ),
    );
  }
}

class _StopsList extends StatelessWidget {
  const _StopsList({required this.stops});

  final List<RouteStop> stops;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          ...stops.map((stop) {
            final isLast = stops.last == stop;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: theme.colorScheme.primary,
                          width: 2,
                        ),
                      ),
                    ),
                    if (!isLast)
                      Container(
                        width: 2,
                        height: 24,
                        color: theme.colorScheme.primary.withValues(alpha: 0.2),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stop.stopName,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final DutyStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final (label, color) = switch (status) {
      DutyStatus.scheduled => (l10n.scheduled, Colors.blueGrey),
      DutyStatus.active => (l10n.activeStatus, Colors.orange),
      DutyStatus.completed => (l10n.completedStatus, Colors.green),
      DutyStatus.cancelled => (l10n.cancelledStatus, Colors.red),
      DutyStatus.unknown => (l10n.unknownStatus, Colors.grey),
    };

    return StatusPill(label: label, color: color);
  }
}
