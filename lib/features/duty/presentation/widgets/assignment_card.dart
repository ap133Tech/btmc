// lib/features/duty/presentation/widgets/assignment_card.dart

import 'package:flutter/material.dart';

import '../../domain/entities/assignment.dart';

/// Displays a single duty assignment with its route, bus, crew and status.
class AssignmentCard extends StatelessWidget {
  const AssignmentCard({super.key, required this.assignment});

  final Assignment assignment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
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
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                _StatusChip(status: assignment.status),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${assignment.route.startLocation} → ${assignment.route.endLocation}',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            _InfoRow(
              icon: Icons.directions_bus,
              text: '${assignment.bus.busNumber} '
                  '(${assignment.bus.registrationNumber})',
            ),
            _InfoRow(icon: Icons.event, text: assignment.date),
            _InfoRow(icon: Icons.route, text: '${assignment.route.totalKm} km'),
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
          ],
        ),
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

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }
}
