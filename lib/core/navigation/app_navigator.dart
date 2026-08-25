// lib/core/navigation/app_navigator.dart

import 'package:material_ui/material_ui.dart';
import 'package:injectable/injectable.dart';

import 'app_routes.dart';

/// Central navigation service. Wraps a global [NavigatorState] key so any
/// layer (blocs, interceptors, services) can navigate without a
/// [BuildContext].
///
/// Registered as a singleton and handed to `MaterialApp.navigatorKey`.
@lazySingleton
class AppNavigator {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  NavigatorState get _navigator => navigatorKey.currentState!;

  /// Push a new named route on top of the stack.
  Future<T?> push<T>(String routeName, {Object? arguments}) =>
      _navigator.pushNamed<T>(routeName, arguments: arguments);

  /// Replace the current route with a new one.
  Future<T?> replaceWith<T, TO>(String routeName, {Object? arguments}) =>
      _navigator.pushReplacementNamed<T, TO>(routeName, arguments: arguments);

  /// Push a route and remove everything below it (e.g. after login/logout).
  Future<T?> pushAndClearStack<T>(String routeName, {Object? arguments}) =>
      _navigator.pushNamedAndRemoveUntil<T>(
        routeName,
        (route) => false,
        arguments: arguments,
      );

  /// Pop the top-most route.
  void pop<T>([T? result]) => _navigator.pop<T>(result);

  bool canPop() => _navigator.canPop();

  // ---- Convenience shortcuts for common destinations -----------------------

  Future<void> goToLogin() => pushAndClearStack(AppRoutes.login);

  Future<void> goToShell() => pushAndClearStack(AppRoutes.shell);

  Future<void> goToOtpVerify(String mobileNumber) =>
      push(AppRoutes.otpVerify, arguments: mobileNumber);
}
