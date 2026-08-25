// lib/features/duty/presentation/widgets/assignment_card.dart

import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/navigation/app_routes.dart';
import '../../../../shared/widgets/status_pill.dart';
import '../../domain/entities/assignment.dart';
import '../../domain/entities/route_stop.dart';

/// Displays a single duty assignment with its route, bus, crew and status.
/// Includes an expandable section to view all route stops.
class AssignmentCard extends StatefulWidget {
  const AssignmentCard({super.key, required this.assignment});

  final Assignment assignment;

  @override
  State<AssignmentCard> createState() => _AssignmentCardState();
}

class _AssignmentCardState extends State<AssignmentCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final assignment = widget.assignment;

    final showRouteSubtitle =
        assignment.route.startLocation != 'N/A' ||
        assignment.route.endLocation != 'N/A';

    final busInfo = assignment.bus.busNumber == 'N/A'
        ? assignment.bus.registrationNumber
        : '${assignment.bus.busNumber} (${assignment.bus.registrationNumber})';

    final displayDate = assignment.date.isEmpty ? 'Date TBD' : assignment.date;

    final showKm =
        assignment.route.totalKm != '0' && assignment.route.totalKm != 'N/A';

    final hasStops = assignment.route.stops.isNotEmpty;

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
                    text: 'Driver: ${assignment.driverName}',
                  ),
                if (assignment.conductorName != null)
                  _InfoRow(
                    icon: Icons.person_outline,
                    text: 'Conductor: ${assignment.conductorName}',
                  ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      final now = DateTime.now();
                      final today = DateTime(now.year, now.month, now.day);
                      try {
                        final assignDate = DateTime.parse(assignment.date);
                        if (assignDate.isAfter(today)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Expenses can only be submitted on or after the duty date.',
                              ),
                            ),
                          );
                          return;
                        }
                      } catch (_) {}

                      getIt<AppNavigator>().push(
                        AppRoutes.submitExpense,
                        arguments: assignment,
                      );
                    },
                    icon: const Icon(Icons.add_circle_outline, size: 18),
                    label: const Text(
                      'SUBMIT EXPENSE',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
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
                      _isExpanded ? 'Hide Route Stops' : 'View Route Stops',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${assignment.route.stops.length} stops',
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
                      const SizedBox(height: 12), // Spacing for the line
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
    final (label, color) = switch (status) {
      DutyStatus.scheduled => ('Scheduled', Colors.blueGrey),
      DutyStatus.active => ('Active', Colors.orange),
      DutyStatus.completed => ('Completed', Colors.green),
      DutyStatus.cancelled => ('Cancelled', Colors.red),
      DutyStatus.unknown => ('Unknown', Colors.grey),
    };

    return StatusPill(label: label, color: color);
  }
}
