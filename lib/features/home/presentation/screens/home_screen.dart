import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/language_dialog.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/navigation/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/brand_header.dart';
import '../../../../shared/widgets/status_pill.dart';
import '../../../duty/domain/entities/assignment.dart';
import '../../../duty/domain/usecases/assignment_params.dart';
import '../../../duty/presentation/bloc/duty_bloc.dart';
import '../../../notifications/presentation/bloc/notifications_bloc.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _HomeView();
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;

    // Watch profile state
    final profileState = context.watch<ProfileBloc>().state;

    final profile = profileState.profile;
    final userName = profile?.name ?? 'BTMS Crew';
    final userRole = profile?.role ?? 'Staff';
    final staffId = profile?.id != null
        ? 'ID-${profile!.id.toString().padLeft(3, '0')}'
        : 'ID-000';

    final textPrimary = isDark ? Colors.white : theme.colorScheme.onSurface;
    final textSecondary = isDark
        ? Colors.white70
        : theme.colorScheme.onSurface.withValues(alpha: 0.6);

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BlocBuilder<NotificationsBloc, NotificationsState>(
            builder: (context, notificationState) {
              final unreadCount = notificationState.unreadCount;
              return BrandHeader(
                title: userName,
                subtitle: '$userRole • $staffId',
                actions: [
                  HeaderIconButton(
                    icon: Icons.translate,
                    onTap: () => showLanguageDialog(context),
                  ),
                  IconButton(
                    onPressed: () async {
                      await getIt<AppNavigator>().push(AppRoutes.notifications);
                      if (context.mounted) {
                        context.read<NotificationsBloc>().add(
                          const NotificationsRequested(),
                        );
                      }
                    },
                    icon: Badge(
                      label: Text(unreadCount.toString()),
                      isLabelVisible: unreadCount > 0,
                      child: const Icon(
                        Icons.notifications_outlined,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          Expanded(
            child: BlocBuilder<DutyBloc, DutyState>(
              builder: (context, state) {
                if (state.isLoading && state.assignments.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                final assignments = state.assignments;
                final todayStr = DateTime.now().toString().split(' ').first;

                // Find today's assignment (with original fallback logic)
                Assignment? todayAssignment;
                if (assignments.isNotEmpty) {
                  try {
                    todayAssignment = assignments.firstWhere(
                      (a) => a.date.startsWith(todayStr),
                    );
                  } catch (_) {
                    // Fallback: show the first available duty as primary
                    todayAssignment = assignments.first;
                  }
                }

                // Everything else goes to the upcoming list
                final otherUpcoming = assignments
                    .where((a) => a.id != todayAssignment?.id)
                    .toList();

                return RefreshIndicator(
                  onRefresh: () async {
                    context.read<DutyBloc>().add(
                      const DutyRequested(
                        params: AssignmentParams(scope: 'upcoming'),
                      ),
                    );
                    context.read<ProfileBloc>().add(const ProfileRequested());
                    context.read<NotificationsBloc>().add(
                      const NotificationsRequested(),
                    );
                  },
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      Text(
                        l10n.goodMorningFieldStaff,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: textSecondary,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        userName,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (todayAssignment != null)
                        _TodayAssignmentCard(
                          assignment: todayAssignment,
                          isDark: isDark,
                        ),
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.upcomingDuties,
                            style: TextStyle(
                              color: textSecondary,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              letterSpacing: 1.1,
                            ),
                          ),
                          TextButton(
                            onPressed: () => getIt<AppNavigator>().push(
                              AppRoutes.allAssignments,
                            ),
                            child: Text(l10n.seeMore),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (otherUpcoming.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Text(
                              l10n.noUpcomingDuties,
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ),
                        )
                      else
                        ...otherUpcoming.map(
                          (a) =>
                              _DutySummaryCard(assignment: a, isDark: isDark),
                        ),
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
}

class _TodayAssignmentCard extends StatelessWidget {
  const _TodayAssignmentCard({required this.assignment, required this.isDark});

  final Assignment assignment;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final textPrimary = isDark ? Colors.white : theme.colorScheme.onSurface;
    final textSecondary = isDark
        ? Colors.white70
        : theme.colorScheme.onSurface.withValues(alpha: 0.6);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1E293B).withValues(alpha: 0.5)
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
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
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.indigo.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  l10n.todaysAssignment,
                  style: const TextStyle(
                    color: AppColors.indigo,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              StatusPill(
                label: l10n.scheduled,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.1)
                    : Colors.grey.shade200,
                textColor: textSecondary,
              ),
            ],
          ),
          const SizedBox(height: 24),
          _DetailRow(
            label: l10n.busRegistration,
            value: assignment.bus.registrationNumber,
            isDark: isDark,
          ),
          _DetailRow(
            label: l10n.scheduledRoute,
            value: assignment.route.name,
            isDark: isDark,
          ),
          _DetailRow(
            label: l10n.totalKmIndex,
            value: '${assignment.route.totalKm} ${l10n.totalKm}',
            isDark: isDark,
          ),
          _DetailRow(
            label: l10n.peerPartner,
            value: assignment.conductorName ?? assignment.driverName ?? 'TBD',
            valueColor: AppColors.indigo,
            isDark: isDark,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    getIt<AppNavigator>().push(
                      AppRoutes.dutyDetails,
                      arguments: assignment,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.2)
                          : theme.colorScheme.outline,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n.timeline,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.arrow_forward, color: textPrimary, size: 16),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    final now = DateTime.now();
                    final today = DateTime(now.year, now.month, now.day);
                    try {
                      final assignDate = DateTime.parse(assignment.date);
                      if (assignDate.isAfter(today)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.expenseDateWarning)),
                        );
                        return;
                      }
                    } catch (_) {}

                    await getIt<AppNavigator>().push(
                      AppRoutes.submitExpense,
                      arguments: assignment,
                    );
                    if (context.mounted) {
                      context.read<DutyBloc>().add(
                        const DutyRequested(
                          params: AssignmentParams(scope: 'upcoming'),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.indigo,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    l10n.expense,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => getIt<AppNavigator>().push(
                    AppRoutes.ticketIssuances,
                    arguments: assignment.id,
                  ),
                  icon: const Icon(
                    Icons.confirmation_number_outlined,
                    size: 18,
                  ),
                  label: Text(
                    l10n.tickets,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await getIt<AppNavigator>().push(
                      AppRoutes.submitCash,
                      arguments: assignment,
                    );
                    if (context.mounted) {
                      context.read<DutyBloc>().add(
                        const DutyRequested(
                          params: AssignmentParams(scope: 'upcoming'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.attach_money, size: 18),
                  label: Text(
                    l10n.cashBox,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DutySummaryCard extends StatelessWidget {
  const _DutySummaryCard({required this.assignment, required this.isDark});

  final Assignment assignment;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                assignment.route.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${assignment.bus.registrationNumber} • ${assignment.date}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => getIt<AppNavigator>().push(
                AppRoutes.dutyDetails,
                arguments: assignment,
              ),
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => getIt<AppNavigator>().push(
                    AppRoutes.ticketIssuances,
                    arguments: assignment.id,
                  ),
                  icon: const Icon(
                    Icons.confirmation_number_outlined,
                    size: 18,
                  ),
                  label: Text(l10n.tickets),
                ),
                TextButton.icon(
                  onPressed: () async {
                    await getIt<AppNavigator>().push(
                      AppRoutes.submitCash,
                      arguments: assignment,
                    );
                    if (context.mounted) {
                      context.read<DutyBloc>().add(
                        const DutyRequested(
                          params: AssignmentParams(scope: 'upcoming'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.attach_money, size: 18),
                  label: Text(l10n.cash),
                ),
                TextButton.icon(
                  onPressed: () async {
                    final now = DateTime.now();
                    final today = DateTime(now.year, now.month, now.day);
                    try {
                      final assignDate = DateTime.parse(assignment.date);
                      if (assignDate.isAfter(today)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.expenseDateWarning)),
                        );
                        return;
                      }
                    } catch (_) {}

                    await getIt<AppNavigator>().push(
                      AppRoutes.submitExpense,
                      arguments: assignment,
                    );
                    if (context.mounted) {
                      context.read<DutyBloc>().add(
                        const DutyRequested(
                          params: AssignmentParams(scope: 'upcoming'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: Text(l10n.expense),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
    required this.isDark,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelColor = isDark
        ? Colors.white.withValues(alpha: 0.4)
        : theme.colorScheme.onSurface.withValues(alpha: 0.5);
    final valColor =
        valueColor ?? (isDark ? Colors.white : theme.colorScheme.onSurface);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(label, style: TextStyle(color: labelColor, fontSize: 14)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: valColor,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
