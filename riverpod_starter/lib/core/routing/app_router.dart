import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_starter/core/routing/app_route.dart';
import 'package:riverpod_starter/feature/home/views/home_view.dart';
import 'package:riverpod_starter/feature/login/model/auth_status.dart';
import 'package:riverpod_starter/feature/login/views/lock_view.dart';
import 'package:riverpod_starter/feature/login/views/login_view.dart';
import 'package:riverpod_starter/feature/root_detection/views/root_detection_view.dart';
import 'package:riverpod_starter/feature/splash/views/splash_view.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

/// Builds the app's [GoRouter].
///
/// [refreshListenable] fires whenever the auth status changes and
/// [authStatus] reads the current one; the redirect then sends the user to
/// the right place. Each state-management flavor adapts its own auth
/// controller to these two parameters.
GoRouter createAppRouter({
  required Listenable refreshListenable,
  required AuthStatus Function() authStatus,
}) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoute.splash.path,
    debugLogDiagnostics: true,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final location = state.matchedLocation;
      return switch (authStatus()) {
        AuthStatus.unknown =>
          location == AppRoute.splash.path ? null : AppRoute.splash.path,
        AuthStatus.compromised =>
          location == AppRoute.rootDetection.path
              ? null
              : AppRoute.rootDetection.path,
        AuthStatus.locked =>
          location == AppRoute.lock.path ? null : AppRoute.lock.path,
        AuthStatus.unauthenticated =>
          location == AppRoute.login.path ? null : AppRoute.login.path,
        AuthStatus.authenticated =>
          location == AppRoute.login.path ||
                  location == AppRoute.lock.path ||
                  location == AppRoute.splash.path ||
                  location == AppRoute.rootDetection.path
              ? AppRoute.home.path
              : null,
      };
    },
    routes: [
      GoRoute(
        path: AppRoute.splash.path,
        name: AppRoute.splash.name,
        builder: (context, state) => const SplashView(),
      ),
      GoRoute(
        path: AppRoute.rootDetection.path,
        name: AppRoute.rootDetection.name,
        builder: (context, state) => const RootDetectionView(),
      ),
      GoRoute(
        path: AppRoute.login.path,
        name: AppRoute.login.name,
        builder: (context, state) => const LoginView(),
      ),
      GoRoute(
        path: AppRoute.lock.path,
        name: AppRoute.lock.name,
        builder: (context, state) => const LockView(),
      ),
      GoRoute(
        path: AppRoute.home.path,
        name: AppRoute.home.name,
        builder: (context, state) => const HomeView(),
      ),
    ],
  );
}
