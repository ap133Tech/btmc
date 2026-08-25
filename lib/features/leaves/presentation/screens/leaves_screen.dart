import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/brand_header.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../../../shared/widgets/status_pill.dart';
import '../../domain/entities/leave_request.dart';
import '../bloc/leaves_bloc.dart';
import '../widgets/apply_leave_sheet.dart';

class LeavesScreen extends StatelessWidget {
  const LeavesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LeavesBloc>(
      create: (_) => getIt<LeavesBloc>()..add(const LeavesRequested()),
      child: const _LeavesView(),
    );
  }
}

class _LeavesView extends StatelessWidget {
  const _LeavesView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showApplyLeaveSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Apply Leave'),
      ),
      body: Column(
        children: [
          const BrandHeader(
            title: 'My Leaves',
            subtitle: 'Track your leave requests',
          ),
          Expanded(
            child: BlocConsumer<LeavesBloc, LeavesState>(
              listenWhen: (p, c) =>
                  c.status == LeavesStatus.failure && c.errorMessage != null,
              listener: (context, state) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.errorMessage ?? 'Something went wrong'),
                  ),
                );
              },
              builder: (context, state) {
                if (state.isLoading && state.leaves.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.leaves.isEmpty) {
                  return const EmptyStateView(
                    icon: Icons.beach_access,
                    message: 'No leave requests yet',
                    description: 'Your leave applications will show up here.',
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async =>
                      context.read<LeavesBloc>().add(const LeavesRequested()),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.leaves.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) =>
                        _LeaveTile(leave: state.leaves[index]),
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

class _LeaveTile extends StatelessWidget {
  const _LeaveTile({required this.leave});

  final LeaveRequest leave;

  String _formatDate(String dateStr) {
    if (dateStr.isEmpty) return 'N/A';
    try {
      // Split by T or space to get just the date part.
      final dateOnly = dateStr.split('T').first.split(' ').first;
      final parts = dateOnly.split('-');
      if (parts.length == 3) {
        final year = parts[0];
        final month = _monthName(int.parse(parts[1]));
        final day = parts[2];
        return '$day $month $year';
      }
      return dateOnly;
    } catch (_) {
      return dateStr;
    }
  }

  String _monthName(int m) {
    const names = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return (m >= 1 && m <= 12) ? names[m] : m.toString();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (label, color) = switch (leave.status) {
      LeaveStatus.pending => ('Pending', AppColors.warning),
      LeaveStatus.approved => ('Approved', AppColors.success),
      LeaveStatus.rejected => ('Rejected', AppColors.danger),
      LeaveStatus.unknown => ('Unknown', AppColors.neutral),
    };

    final isEmergency = leave.isEmergency;
    final typeLabel = leave.typeLabel ?? (isEmergency ? 'Emergency' : 'Normal');

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: theme.colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: (isEmergency ? AppColors.danger : AppColors.indigo)
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isEmergency ? Icons.emergency : Icons.calendar_today,
                    color: isEmergency ? AppColors.danger : AppColors.indigo,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatDate(leave.startDate),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'to ${_formatDate(leave.endDate)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                StatusPill(label: label.toUpperCase(), color: color),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _InfoBadge(
                  label: typeLabel,
                  color: isEmergency ? AppColors.danger : AppColors.indigo,
                ),
                const SizedBox(width: 8),
                if (leave.documents.isNotEmpty)
                  _InfoBadge(
                    label: '${leave.documents.length} Docs',
                    color: AppColors.neutral,
                    icon: Icons.attach_file,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Reason:',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              leave.reason,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            if (leave.description != null && leave.description!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                leave.description!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            if (leave.user != null) ...[
              const Divider(height: 24),
              Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Text(
                      leave.user!.name.isNotEmpty ? leave.user!.name[0] : '?',
                      style: TextStyle(
                        fontSize: 10,
                        color: theme.colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      leave.user!.name,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (leave.user!.empId != null)
                    Text(
                      leave.user!.empId!,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.5,
                        ),
                        fontFamily: 'monospace',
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

class _InfoBadge extends StatelessWidget {
  const _InfoBadge({required this.label, required this.color, this.icon});

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
