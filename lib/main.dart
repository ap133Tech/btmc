import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection.dart';
import 'core/navigation/app_navigator.dart';
import 'core/navigation/app_routes.dart';
import 'core/navigation/route_generator.dart';
import 'core/network/auth_event_bus.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Wires up get_it (Dio, storage, blocs, use cases, ...). `@preResolve`
  // dependencies like SharedPreferences are awaited here.
  await configureDependencies();

  runApp(const BtmsApp());
}

class BtmsApp extends StatelessWidget {
  const BtmsApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appNavigator = getIt<AppNavigator>();

    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(create: (_) => getIt<AuthBloc>()),
        BlocProvider<ThemeCubit>(create: (_) => getIt<ThemeCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'BTMS Mobile App',
            debugShowCheckedModeBanner: false,
            navigatorKey: appNavigator.navigatorKey,
            onGenerateRoute: RouteGenerator.onGenerateRoute,
            initialRoute: AppRoutes.splash,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            // AuthGate wraps every route so auth transitions drive navigation
            // globally, regardless of which screen is on top.
            builder: (context, child) => AuthGate(child: child!),
          );
        },
      ),
    );
  }
}

/// Central place that reacts to authentication changes and navigates
/// accordingly, using the [AppNavigator] (no BuildContext coupling).
///
/// - Auth state -> authenticated: go to the shell, clearing the stack.
/// - Auth state -> unauthenticated (logout / expired): go to login.
/// - A 401/403 caught by the interceptor (via [AuthEventBus]) triggers logout.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key, required this.child});

  final Widget child;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final StreamSubscription<void> _unauthorizedSub;

  @override
  void initState() {
    super.initState();
    _unauthorizedSub = getIt<AuthEventBus>().unauthorizedStream.listen((_) {
      if (!mounted) return;
      // Session died server-side; tell the bloc so state stays consistent.
      context.read<AuthBloc>().add(const AuthLoggedOut());
    });
  }

  @override
  void dispose() {
    _unauthorizedSub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final navigator = getIt<AppNavigator>();

    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          (current.status == AuthStatus.authenticated ||
              current.status == AuthStatus.unauthenticated),
      listener: (context, state) {
        switch (state.status) {
          case AuthStatus.authenticated:
            navigator.goToShell();
            break;
          case AuthStatus.unauthenticated:
            navigator.goToLogin();
            break;
          default:
            break;
        }
      },
      child: widget.child,
    );
  }
}
