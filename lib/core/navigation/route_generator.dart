// lib/core/navigation/route_generator.dart

import 'package:material_ui/material_ui.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/otp_verification_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/duty/domain/entities/assignment.dart';
import '../../features/duty/presentation/screens/all_assignments_screen.dart';
import '../../features/duty/presentation/screens/duty_details_screen.dart';
import '../../features/finance/presentation/screens/submit_cash_screen.dart';
import '../../features/finance/presentation/screens/submit_expense_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/reports/presentation/screens/daily_cash_reports_screen.dart';
import '../../features/tickets/presentation/screens/ticket_issuances_screen.dart';
import '../../shared/widgets/main_shell.dart';
import 'app_routes.dart';

/// Builds routes for [Navigator.onGenerateRoute]. Keeps all wiring between a
/// route name and its screen in one place (the Navigator equivalent of the
/// old GoRouter route table).
class RouteGenerator {
  const RouteGenerator._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return _page(const SplashScreen(), settings);
      case AppRoutes.login:
        return _page(const LoginScreen(), settings);
      case AppRoutes.otpVerify:
        final mobileNumber = settings.arguments as String? ?? '';
        return _page(
          OtpVerificationScreen(mobileNumber: mobileNumber),
          settings,
        );
      case AppRoutes.shell:
        final initialTab = settings.arguments as ShellTab? ?? ShellTab.home;
        return _page(MainShell(initialTab: initialTab), settings);
      case AppRoutes.notifications:
        return _page(const NotificationsScreen(), settings);
      case AppRoutes.submitExpense:
        return _page(
          SubmitExpenseScreen(assignment: settings.arguments as Assignment?),
          settings,
        );
      case AppRoutes.dutyDetails:
        return _page(
          DutyDetailsScreen(assignment: settings.arguments as Assignment),
          settings,
        );
      case AppRoutes.allAssignments:
        return _page(const AllAssignmentsScreen(), settings);
      case AppRoutes.submitCash:
        final args = settings.arguments;
        if (args is Assignment) {
          return _page(
            SubmitCashScreen(assignment: args, assignmentId: args.id),
            settings,
          );
        }
        return _page(SubmitCashScreen(assignmentId: args as int?), settings);
      case AppRoutes.dailyCashReports:
        return _page(const DailyCashReportsScreen(), settings);
      case AppRoutes.ticketIssuances:
        return _page(
          TicketIssuancesScreen(assignmentId: settings.arguments as int?),
          settings,
        );
      default:
        return _page(
          Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
          settings,
        );
    }
  }

  static MaterialPageRoute<dynamic> _page(
    Widget child,
    RouteSettings settings,
  ) {
    return MaterialPageRoute<dynamic>(
      builder: (_) => child,
      settings: settings,
    );
  }
}
