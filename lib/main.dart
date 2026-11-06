import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/config/app_config.dart';
import 'core/di/injection.dart';
import 'core/localization/app_localizations.dart';
import 'core/navigation/app_navigator.dart';
import 'core/navigation/app_routes.dart';
import 'core/navigation/route_generator.dart';
import 'core/network/auth_event_bus.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/language/presentation/bloc/language_cubit.dart';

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
        BlocProvider<LanguageCubit>(create: (_) => getIt<LanguageCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return BlocBuilder<LanguageCubit, Locale>(
            builder: (context, currentLocale) {
              return MaterialApp(
                title: '',
                debugShowCheckedModeBanner: false,
                navigatorKey: appNavigator.navigatorKey,
                onGenerateRoute: RouteGenerator.onGenerateRoute,
                initialRoute: AppRoutes.splash,
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: themeMode,
                locale: currentLocale,
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  ...GlobalMaterialLocalizations.delegates,
                ],

                // AuthGate wraps every route so auth transitions drive navigation
                // globally, regardless of which screen is on top.
                builder: (context, child) => AuthGate(child: child!),
              );
            },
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
    // --- LICENSE CHECK BLOCK ---
    // If the license is expired, block all app access.
    if (AppConfig.isLicenseExpired) {
      return const _LicenseExpiredScreen();
    }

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

/// Screen displayed when license expires (after October 1).
class _LicenseExpiredScreen extends StatelessWidget {
  const _LicenseExpiredScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.all(24),
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red.shade500.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.lock_clock_rounded,
                size: 64,
                color: Colors.red.shade400,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'App Access Suspended',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'The app license or trial period has expired. Please contact the administrator to restore access.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
