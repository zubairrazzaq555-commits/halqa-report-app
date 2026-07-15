import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/presentation/admin_dashboard_view.dart';
import '../../features/auth/domain/app_user.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/views/splash_view.dart';
import '../../features/auth/presentation/views/login_view.dart';
import '../../features/circle_reporting/domain/report_model.dart';
import '../../features/circle_reporting/presentation/views/circle_home_view.dart';
import '../../features/nazim_dashboard/presentation/views/nazim_dashboard_view.dart';
import '../../features/nazim_dashboard/presentation/views/report_detail_view.dart';

/// Named route constants for type-safe navigation.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String circleHome = '/circle-home';
  static const String nazimDashboard = '/nazim-dashboard';
  static const String adminDashboard = '/admin-dashboard';
  static const String reportDetail = '/report-detail';
}

/// Application router configuration using GoRouter with auth-aware redirects.
///
/// The router listens to [AuthController] state changes via a [Listenable]
/// notifier and re-evaluates redirects whenever the auth state changes.
class AppRouter {
  AppRouter._();

  /// Creates a [GoRouter] instance scoped to the given [WidgetRef].
  ///
  /// This must be called from within the widget tree so that we can
  /// read the [authControllerProvider] for redirect logic.
  static GoRouter router(Ref ref) {
    // Create a ChangeNotifier that fires whenever authControllerProvider changes.
    final authNotifier = _AuthRouterNotifier(ref);

    return GoRouter(
      initialLocation: AppRoutes.splash,
      debugLogDiagnostics: true,
      refreshListenable: authNotifier,
      redirect: (context, state) {
        final authState = ref.read(authControllerProvider);
        final isLoggedIn = authState.isAuthenticated;
        final isLoading = authState.isLoading;
        final currentPath = state.matchedLocation;

        // While loading (splash checking auth), don't redirect
        if (isLoading) return null;

        // Public routes that don't require auth
        final isOnSplash = currentPath == AppRoutes.splash;
        final isOnLogin = currentPath == AppRoutes.login;
        final isOnPublicRoute = isOnSplash || isOnLogin;

        // Not logged in → force to login (unless already there)
        if (!isLoggedIn) {
          return isOnLogin ? null : AppRoutes.login;
        }

        // Logged in but on a public route → redirect to role home
        if (isLoggedIn && isOnPublicRoute) {
          return _homeRouteForRole(authState.user!.role);
        }

        // Already on a valid protected route → no redirect
        return null;
      },
      routes: [
        GoRoute(
          path: AppRoutes.splash,
          name: 'splash',
          builder: (context, state) => const SplashView(),
        ),
        GoRoute(
          path: AppRoutes.login,
          name: 'login',
          builder: (context, state) => const LoginView(),
        ),
        GoRoute(
          path: AppRoutes.circleHome,
          name: 'circle-home',
          builder: (context, state) => const CircleHomeView(),
        ),
        GoRoute(
          path: AppRoutes.nazimDashboard,
          name: 'nazim-dashboard',
          builder: (context, state) => const NazimDashboardView(),
        ),
        GoRoute(
          path: AppRoutes.adminDashboard,
          name: 'admin-dashboard',
          builder: (context, state) => const AdminDashboardView(),
        ),
        GoRoute(
          path: AppRoutes.reportDetail,
          name: 'report-detail',
          builder: (context, state) {
            final report = state.extra as ReportModel;
            return ReportDetailView(report: report);
          },
        ),
      ],
    );
  }

  /// Map a [UserRole] to the appropriate home route.
  static String _homeRouteForRole(UserRole role) {
    switch (role) {
      case UserRole.circle:
        return AppRoutes.circleHome;
      case UserRole.nazim:
        return AppRoutes.nazimDashboard;
      case UserRole.admin:
        return AppRoutes.adminDashboard;
    }
  }
}



/// A [ChangeNotifier] that bridges Riverpod's [AuthState] into
/// GoRouter's [refreshListenable] mechanism.
///
/// Whenever the auth state changes, it calls [notifyListeners()]
/// which triggers GoRouter to re-evaluate its redirect logic.
class _AuthRouterNotifier extends ChangeNotifier {
  _AuthRouterNotifier(this._ref) {
    _ref.listen<AuthState>(authControllerProvider, (_, __) {
      notifyListeners();
    });
  }

  final Ref _ref;
}

/// Provider that creates and caches the [GoRouter] instance.
final routerProvider = Provider<GoRouter>((ref) {
  return AppRouter.router(ref);
});
