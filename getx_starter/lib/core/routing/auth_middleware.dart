import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:getx_starter/core/routing/app_route.dart';
import 'package:getx_starter/feature/login/controllers/auth_controller.dart';
import 'package:getx_starter/feature/login/model/auth_status.dart';

/// Where each auth status belongs.
String routeForStatus(AuthStatus status) => switch (status) {
  AuthStatus.unknown => AppRoute.splash.path,
  AuthStatus.compromised => AppRoute.rootDetection.path,
  AuthStatus.locked => AppRoute.lock.path,
  AuthStatus.unauthenticated => AppRoute.login.path,
  AuthStatus.authenticated => AppRoute.home.path,
};

/// Route guard: a page is only reachable when the auth status maps to it.
/// Covers deep links and manual `Get.toNamed`; status *changes* are handled
/// by `AuthController`'s navigation worker.
class AuthMiddleware extends GetMiddleware {
  AuthMiddleware({super.priority = 0});

  @override
  RouteSettings? redirect(String? route) {
    final status = Get.find<AuthController>().status.value;
    if (status == AuthStatus.unknown) return null; // splash decides
    final target = routeForStatus(status);
    return route == target ? null : RouteSettings(name: target);
  }
}
