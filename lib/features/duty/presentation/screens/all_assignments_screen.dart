import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/domain/pagination_meta.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../../../../shared/widgets/brand_header.dart';
import '../../../../shared/widgets/state_views.dart';
import '../bloc/duty_bloc.dart';
import '../../domain/usecases/assignment_params.dart';
import '../widgets/assignment_card.dart';

class AllAssignmentsScreen extends StatefulWidget {
  const AllAssignmentsScreen({super.key});

  @override
  State<AllAssignmentsScreen> createState() => _AllAssignmentsScreenState();
}

class _AllAssignmentsScreenState extends State<AllAssignmentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DutyBloc>(
      create: (_) => getIt<DutyBloc>()
        ..add(const DutyRequested(params: AssignmentParams(scope: 'upcoming'))),
      child: Builder(
        builder: (context) {
          return Scaffold(
            body: Column(
              children: [
                BrandHeader(
                  title: 'All Assignments',
                  subtitle: 'View your duty history & upcoming trips',
                  showBack: true,
                  onBack: () => getIt<AppNavigator>().pop(),
                  actions: [
                    HeaderIconButton(
                      icon: Icons.calendar_month_outlined,
                      onTap: () async {
                        final range = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime(2024),
                          lastDate: DateTime(2027),
                          helpText: 'MONTHLY VIEW RANGE',
                        );
                        if (range != null && context.mounted) {
                          context.read<DutyBloc>().add(
                            DutyRequested(
                              params: AssignmentParams(
                                startDate: range.start
                                    .toString()
                                    .split(' ')
                                    .first,
                                endDate: range.end.toString().split(' ').first,
                                scope: 'all',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
                TabBar(
                  controller: _tabController,
                  onTap: (index) {
                    final scope = switch (index) {
                      0 => 'upcoming',
                      1 => 'past',
                      _ => 'all',
                    };
                    context.read<DutyBloc>().add(
                      DutyRequested(params: AssignmentParams(scope: scope)),
                    );
                  },
                  tabs: const [
                    Tab(text: 'Upcoming'),
                    Tab(text: 'Past'),
                    Tab(text: 'All'),
                  ],
                ),
                Expanded(
                  child: BlocConsumer<DutyBloc, DutyState>(
                    listenWhen: (p, c) =>
                        c.status == DutyStatusView.failure &&
                        c.errorMessage != null,
                    listener: (context, state) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            state.errorMessage ?? 'Something went wrong',
                          ),
                        ),
                      );
                    },
                    builder: (context, state) {
                      if (state.isLoading && state.assignments.isEmpty) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (state.status == DutyStatusView.failure &&
                          state.assignments.isEmpty) {
                        return ErrorStateView(
                          message:
                              state.errorMessage ?? 'Failed to load duties',
                          onRetry: () {
                            final scope = switch (_tabController.index) {
                              0 => 'upcoming',
                              1 => 'past',
                              _ => 'all',
                            };
                            context.read<DutyBloc>().add(
                              DutyRequested(
                                params: AssignmentParams(scope: scope),
                              ),
                            );
                          },
                        );
                      }

                      if (state.assignments.isEmpty) {
                        return EmptyStateView(
                          icon: Icons.event_busy,
                          message: switch (_tabController.index) {
                            0 => 'No upcoming duties',
                            1 => 'No past duties',
                            _ => 'No duties assigned yet',
                          },
                          description: switch (_tabController.index) {
                            0 => 'Your upcoming trips will appear here.',
                            1 => 'Your duty history will appear here.',
                            _ => 'Your assigned trips will appear here.',
                          },
                        );
                      }

                      return Column(
                        children: [
                          Expanded(
                            child: RefreshIndicator(
                              onRefresh: () async {
                                final scope = switch (_tabController.index) {
                                  0 => 'upcoming',
                                  1 => 'past',
                                  _ => 'all',
                                };
                                context.read<DutyBloc>().add(
                                  DutyRequested(
                                    params: AssignmentParams(scope: scope),
                                  ),
                                );
                              },
                              child: ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: state.assignments.length,
                                itemBuilder: (context, index) => AssignmentCard(
                                  assignment: state.assignments[index],
                                ),
                              ),
                            ),
                          ),
                          if (state.meta != null)
                            _PaginationFooter(meta: state.meta!),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PaginationFooter extends StatelessWidget {
  const _PaginationFooter({required this.meta});
  final PaginationMeta meta;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.1),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Page ${meta.currentPage} of ${meta.lastPage}',
            style: theme.textTheme.bodySmall,
          ),
          Text(
            'Total ${meta.total} Trips',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
