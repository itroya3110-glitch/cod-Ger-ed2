import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Rutas principales de VetET.
abstract final class AppRoutes {
  static const login = '/login';
  static const onboarding = '/onboarding';
  static const home = '/home';
}

/// Router base de la aplicación.
GoRouter createAppRouter({String initialLocation = AppRoutes.login}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const Center(
          child: Text('VetET — Inicio de sesión'),
        ),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const Center(
          child: Text('VetET — Onboarding de clínica'),
        ),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const Center(
          child: Text('VetET — Panel principal'),
        ),
      ),
    ],
  );
}
