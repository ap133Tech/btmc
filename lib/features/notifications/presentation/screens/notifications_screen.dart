import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/brand_header.dart';
import '../../../../shared/widgets/state_views.dart';
import '../bloc/notifications_bloc.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    try {
      final existing = context.read<NotificationsBloc>();
      return BlocProvider.value(
        value: existing..add(const NotificationsRequested()),
        child: const _NotificationsView(),
      );
    } catch (_) {
      return BlocProvider<NotificationsBloc>(
        create: (_) =>
            getIt<NotificationsBloc>()..add(const NotificationsRequested()),
        child: const _NotificationsView(),
      );
    }
  }
}

class _NotificationsView extends StatelessWidget {
  const _NotificationsView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      body: Column(
        children: [
          BrandHeader(
            title: l10n.notifications,
            subtitle: l10n.updatesAndAlerts,
            showBack: true,
            onBack: () => getIt<AppNavigator>().pop(),
            actions: [
              HeaderIconButton(
                icon: Icons.done_all,
                onTap: () => context.read<NotificationsBloc>().add(
                  const NotificationsMarkAllRead(),
                ),
              ),
            ],
          ),
          Expanded(
            child: BlocConsumer<NotificationsBloc, NotificationsState>(
              listenWhen: (p, c) =>
                  c.status == NotificationsStatus.failure &&
                  c.errorMessage != null,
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
                if (state.isLoading && state.notifications.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.notifications.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.notifications_off_outlined,
                    message: l10n.noNotifications,
                    description: l10n.youAreAllCaughtUp,
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async => context.read<NotificationsBloc>().add(
                    const NotificationsRequested(),
                  ),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.notifications.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = state.notifications[index];
                      return _NotificationTile(
                        title: item.title,
                        body: item.body,
                        createdAt: item.createdAt,
                        isRead: item.isRead,
                        onTap: item.isRead
                            ? null
                            : () => context.read<NotificationsBloc>().add(
                                NotificationRead(item.id),
                              ),
                      );
                    },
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

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.title,
    required this.body,
    required this.createdAt,
    required this.isRead,
    this.onTap,
  });

  final String title;
  final String body;
  final String createdAt;
  final bool isRead;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: (isRead ? AppColors.neutral : AppColors.warning)
                      .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isRead
                      ? Icons.notifications_none
                      : Icons.notifications_active,
                  color: isRead ? AppColors.neutral : AppColors.warning,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: isRead
                                  ? FontWeight.w500
                                  : FontWeight.bold,
                            ),
                          ),
                        ),
                        if (!isRead)
                          Container(
                            height: 8,
                            width: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.accentDeep,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      body,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.7,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      createdAt,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
