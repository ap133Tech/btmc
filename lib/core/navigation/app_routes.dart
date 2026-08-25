// lib/core/navigation/app_routes.dart

/// Centralised route names used with the [Navigator] and [AppNavigator].
abstract class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const otpVerify = '/otp-verify';

  /// The bottom-navigation shell (Home / Duty / Leaves / Profile).
  static const shell = '/shell';

  static const notifications = '/notifications';
  static const submitExpense = '/expense/submit';
  static const dutyDetails = '/duty/details';
  static const allAssignments = '/duty/all';
  static const submitCash = '/cash/submit';
  static const dailyCashReports = '/reports/daily-cash';
  static const ticketIssuances = '/tickets';
}

/// Tabs hosted inside the main shell, in bottom-navigation order.
enum ShellTab { home, duty, leaves, profile }
