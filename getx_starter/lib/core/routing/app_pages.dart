import 'package:get/get.dart';
import 'package:getx_starter/core/routing/app_route.dart';
import 'package:getx_starter/core/routing/auth_middleware.dart';
import 'package:getx_starter/feature/home/bindings/home_binding.dart';
import 'package:getx_starter/feature/home/views/home_view.dart';
import 'package:getx_starter/feature/login/bindings/lock_binding.dart';
import 'package:getx_starter/feature/login/bindings/login_binding.dart';
import 'package:getx_starter/feature/login/views/lock_view.dart';
import 'package:getx_starter/feature/login/views/login_view.dart';
import 'package:getx_starter/feature/root_detection/views/root_detection_view.dart';
import 'package:getx_starter/feature/splash/views/splash_view.dart';

/// Every page, its binding (page-scoped controllers, disposed with the
/// route) and its guard.
class AppPages {
  AppPages._();

  static final String initial = AppRoute.splash.path;

  static final List<GetPage<dynamic>> pages = [
    GetPage(name: AppRoute.splash.path, page: () => const SplashView()),
    GetPage(
      name: AppRoute.rootDetection.path,
      page: () => const RootDetectionView(),
    ),
    GetPage(
      name: AppRoute.login.path,
      page: () => const LoginView(),
      binding: LoginBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoute.lock.path,
      page: () => const LockView(),
      binding: LockBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoute.home.path,
      page: () => const HomeView(),
      binding: HomeBinding(),
      middlewares: [AuthMiddleware()],
    ),
  ];
}
