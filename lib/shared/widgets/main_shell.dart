import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/injection.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../features/duty/domain/usecases/assignment_params.dart';
import '../../features/duty/presentation/bloc/duty_bloc.dart';
import '../../features/duty/presentation/screens/duty_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/leaves/presentation/bloc/leaves_bloc.dart';
import '../../features/leaves/presentation/screens/leaves_screen.dart';
import '../../features/notifications/presentation/bloc/notifications_bloc.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';

/// Bottom-navigation container hosting the four primary tabs.
///
/// Replaces GoRouter's `ShellRoute`: an [IndexedStack] keeps each tab's state
/// alive while switching, and the selected index is local widget state.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialTab = ShellTab.home});

  final ShellTab initialTab;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex = widget.initialTab.index;

  static const _tabs = <Widget>[
    HomeScreen(),
    DutyScreen(),
    LeavesScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return MultiBlocProvider(
      providers: [
        BlocProvider<DutyBloc>(
          create: (_) => getIt<DutyBloc>()
            ..add(
              const DutyRequested(params: AssignmentParams(scope: 'upcoming')),
            ),
        ),
        BlocProvider<ProfileBloc>(
          create: (_) => getIt<ProfileBloc>()..add(const ProfileRequested()),
        ),
        BlocProvider<NotificationsBloc>(
          create: (_) =>
              getIt<NotificationsBloc>()..add(const NotificationsRequested()),
        ),
        BlocProvider<LeavesBloc>(
          create: (_) => getIt<LeavesBloc>()..add(const LeavesRequested()),
        ),
      ],
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: _tabs),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              label: l10n.home,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.layers_outlined),
              label: l10n.duty,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.calendar_month_outlined),
              label: l10n.leaves,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline),
              label: l10n.profile,
            ),
          ],
        ),
      ),
    );
  }
}
