import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sizer/sizer.dart';
import 'package:riverpod_starter/core/config/app_config.dart';
import 'package:riverpod_starter/core/constants/app_features.dart';
import 'package:riverpod_starter/core/constants/app_messages.dart';
import 'package:riverpod_starter/core/constants/app_strings.dart';
import 'package:riverpod_starter/core/providers/core_providers.dart';
import 'package:riverpod_starter/core/routing/router_provider.dart';
import 'package:riverpod_starter/core/security/app_guard_mixin.dart';
import 'package:riverpod_starter/core/theme/app_theme.dart';
import 'package:riverpod_starter/core/theme/theme_mode_controller.dart';
import 'package:riverpod_starter/feature/login/controllers/auth_controller.dart';
import 'package:riverpod_starter/feature/login/model/auth_status.dart';
import 'package:riverpod_starter/shared/utils/global_snackbar.dart';
import 'package:riverpod_starter/shared/widgets/connectivity_banner.dart';

class StarterApp extends ConsumerStatefulWidget {
  const StarterApp({super.key});

  @override
  ConsumerState<StarterApp> createState() => _StarterAppState();
}

class _StarterAppState extends ConsumerState<StarterApp>
    with WidgetsBindingObserver, AppGuardMixin<StarterApp> {
  @override
  bool get shouldTrackInactivity =>
      ref.read(authControllerProvider).status == AuthStatus.authenticated;

  @override
  void onInactivityTimeout() {
    // Force logout on inactivity; the router redirects to login.
    ref
        .read(authControllerProvider.notifier)
        .logout(message: AppMessages.inactivityLogout);
    debugPrint('🕒 Session timed out due to inactivity');
  }

  @override
  Widget build(BuildContext context) {
    final goRouter = ref.watch(goRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final connectivity = ref.watch(connectivityServiceProvider);

    // Sizer gives `.w` / `.h` / `.sp` units (see core/responsive/sizer_ext);
    // it rebuilds on every window change, e.g. folding / unfolding.
    return Sizer(
      maxTabletWidth: 1200,
      builder: (context, orientation, screenType) => MaterialApp.router(
        routerConfig: goRouter,
        scaffoldMessengerKey: GlobalSnackbar.scaffoldMessengerKey,
        debugShowCheckedModeBanner: false,
        restorationScopeId: 'app',
        onGenerateTitle: (context) => AppStrings.appName,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        scrollBehavior: const MaterialScrollBehavior().copyWith(
          dragDevices: {
            PointerDeviceKind.mouse,
            PointerDeviceKind.touch,
            PointerDeviceKind.stylus,
            PointerDeviceKind.trackpad,
            PointerDeviceKind.unknown,
          },
        ),
        builder: (context, child) {
          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              resetInactivityTimer();
              FocusManager.instance.primaryFocus?.unfocus();
            },
            onPanDown: (_) => resetInactivityTimer(),
            child: ConnectivityBanner(
              statusStream: connectivity.onStatusChange,
              initialStatus: connectivity.check(),
              child: Consumer(
                builder: (context, ref, _) {
                  final isOffline = ref.watch(offlineModeStateProvider);
                  final label = isOffline ? 'OFFLINE' : AppConfig.instance.name;
                  return AppFeatures.showEnvironmentBanner || isOffline
                      ? Banner(
                          message: label,
                          location: BannerLocation.topEnd,
                          child: child!,
                        )
                      : child!;
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
