import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/sales/presentation/controllers/dashboard_controller.dart';
import '../../features/sales/presentation/controllers/sales_controller.dart';
import '../../features/sales/presentation/pages/dashboard_page.dart';
import '../../features/sales/presentation/pages/sales_page.dart';
import '../di/injection.dart';
import 'app_routes.dart';

/// Rotas com guarda de autenticação: o roteador escuta o [AuthController] e
/// redireciona sempre que o status muda (login, logout, sessão restaurada).
GoRouter createAppRouter(AuthController auth) {
  return GoRouter(
    initialLocation: AppRoutes.sales,
    refreshListenable: auth,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final onAuthPage =
          location == AppRoutes.login || location == AppRoutes.register;

      switch (auth.status) {
        case AuthStatus.unknown:
          return location == AppRoutes.splash ? null : AppRoutes.splash;
        case AuthStatus.unauthenticated:
          return onAuthPage ? null : AppRoutes.login;
        case AuthStatus.authenticated:
          return (onAuthPage || location == AppRoutes.splash) ? AppRoutes.sales : null;
      }
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, __) => const _SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, __) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.sales,
        builder: (_, __) => ChangeNotifierProvider<SalesController>(
          create: (_) => sl<SalesController>()..load(),
          child: const SalesPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (_, __) => ChangeNotifierProvider<DashboardController>(
          create: (_) => sl<DashboardController>()..load(),
          child: const DashboardPage(),
        ),
      ),
    ],
  );
}

class _SplashPage extends StatelessWidget {
  const _SplashPage();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
