import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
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
    final stops = assignment.route.stops;

    return Scaffold(
      body: Column(
        children: [
          BrandHeader(
            title: 'Duty Timeline',
            subtitle: assignment.route.name,
            showBack: true,
            onBack: () => getIt<AppNavigator>().pop(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildInfoCard(theme),
                const SizedBox(height: 24),
                Text(
                  'STOP LIST & SCHEDULE',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 16),
                if (stops.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Text('No stops defined for this route'),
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

  Widget _buildInfoCard(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _InfoRow(
              icon: Icons.directions_bus,
              label: 'Bus',
              value: assignment.bus.registrationNumber,
            ),
            const Divider(height: 24),
            _InfoRow(icon: Icons.event, label: 'Date', value: assignment.date),
            const Divider(height: 24),
            _InfoRow(
              icon: Icons.route,
              label: 'Distance',
              value: '${assignment.route.totalKm} KM',
            ),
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
                    'Sequence: ${stop.sequenceOrder} • ${stop.distanceFromStart} km',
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
