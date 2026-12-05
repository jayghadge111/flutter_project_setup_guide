import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_starter/core/routing/app_router.dart';
import 'package:riverpod_starter/feature/login/controllers/auth_controller.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  // Bridge auth state → Listenable so GoRouter re-runs its redirect when
  // the user logs in or out, without rebuilding the router itself.
  final refresh = ValueNotifier(ref.read(authControllerProvider).status);
  ref.listen(authControllerProvider, (_, next) => refresh.value = next.status);

  final router = createAppRouter(
    refreshListenable: refresh,
    authStatus: () => ref.read(authControllerProvider).status,
  );
  ref.onDispose(() {
    refresh.dispose();
    router.dispose();
  });
  return router;
});
