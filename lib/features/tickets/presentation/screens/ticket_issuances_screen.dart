import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/brand_header.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/ticket_issuance.dart';
import '../bloc/tickets_bloc.dart';

class TicketIssuancesScreen extends StatelessWidget {
  const TicketIssuancesScreen({super.key, this.assignmentId});

  final int? assignmentId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isConductor = context.select<AuthBloc, bool>(
      (bloc) => bloc.state.isConductor,
    );

    if (!isConductor) {
      return Scaffold(
        body: Column(
          children: [
            BrandHeader(
              title: l10n.ticketIssuances,
              showBack: true,
              onBack: () => getIt<AppNavigator>().pop(),
            ),
            Expanded(
              child: EmptyStateView(
                icon: Icons.lock_outline,
                message: l10n.accessDenied,
                description: l10n.onlyConductorsViewTickets,
              ),
            ),
          ],
        ),
      );
    }

    return BlocProvider<TicketsBloc>(
      create: (_) =>
          getIt<TicketsBloc>()
            ..add(TicketsRequested(assignmentId: assignmentId)),
      child: _TicketsView(assignmentId: assignmentId),
    );
  }
}

class _TicketsView extends StatelessWidget {
  const _TicketsView({this.assignmentId});

  final int? assignmentId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      body: Column(
        children: [
          BrandHeader(
            title: l10n.ticketIssuances,
            subtitle: assignmentId != null
                ? '${l10n.booksForAssignment} #$assignmentId'
                : l10n.ticketBooksIssued,
            showBack: true,
            onBack: () => getIt<AppNavigator>().pop(),
          ),
          Expanded(
            child: BlocConsumer<TicketsBloc, TicketsState>(
              listenWhen: (p, c) =>
                  c.status == TicketsStatus.failure && c.errorMessage != null,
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
                if (state.isLoading && state.issuances.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.issuances.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.confirmation_number_outlined,
                    message: l10n.noTicketBooks,
                    description: assignmentId != null
                        ? l10n.noBooksFoundAssignment
                        : l10n.issuedBooksAppearHere,
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async => context.read<TicketsBloc>().add(
                    TicketsRequested(assignmentId: assignmentId),
                  ),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.issuances.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) =>
                        _IssuanceCard(issuance: state.issuances[index]),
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

class _IssuanceCard extends StatelessWidget {
  const _IssuanceCard({required this.issuance});

  final TicketIssuance issuance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final book = issuance.ticketBook;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                color: AppColors.pink.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.confirmation_number,
                color: AppColors.pink,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${l10n.book} ${book.bookNumber ?? 'N/A'}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${l10n.serials} ${book.startSerial}–${book.endSerial} '
                    '(${book.ticketCount} ${l10n.tickets.toLowerCase()})',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${l10n.todaysAssignment} #${issuance.assignmentId ?? 'N/A'} • '
                    '${issuance.issuedAt?.split('T').first ?? l10n.pending}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
