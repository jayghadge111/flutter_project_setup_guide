import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';
import 'package:sizer/sizer.dart';
import 'package:mobx_starter/core/config/app_config.dart';
import 'package:mobx_starter/core/connectivity/connectivity_service.dart';
import 'package:mobx_starter/core/constants/app_features.dart';
import 'package:mobx_starter/core/constants/app_messages.dart';
import 'package:mobx_starter/core/constants/app_strings.dart';
import 'package:mobx_starter/core/di/injection.dart';
import 'package:mobx_starter/core/network/offline_mode_store.dart';
import 'package:mobx_starter/core/security/app_guard_mixin.dart';
import 'package:mobx_starter/core/theme/app_theme.dart';
import 'package:mobx_starter/core/theme/theme_store.dart';
import 'package:mobx_starter/feature/login/controllers/auth_store.dart';
import 'package:mobx_starter/shared/utils/global_snackbar.dart';
import 'package:mobx_starter/shared/widgets/connectivity_banner.dart';

class StarterApp extends StatefulWidget {
  const StarterApp({super.key});

  @override
  State<StarterApp> createState() => _StarterAppState();
}

class _StarterAppState extends State<StarterApp>
    with WidgetsBindingObserver, AppGuardMixin<StarterApp> {
  final AuthStore _auth = getIt();
  final ThemeStore _theme = getIt();
  final OfflineModeStore _offline = getIt();
  final ConnectivityService _connectivity = getIt();

  @override
  bool get shouldTrackInactivity => _auth.isAuthenticated;

  @override
  void onInactivityTimeout() {
    // Force logout on inactivity; the router redirects to login.
    _auth.logout(message: AppMessages.inactivityLogout);
    debugPrint('🕒 Session timed out due to inactivity');
  }

  @override
  Widget build(BuildContext context) {
    // Sizer gives `.w` / `.h` / `.sp` units (see core/responsive/sizer_ext);
    // it rebuilds on every window change, e.g. folding / unfolding.
    return Sizer(
      maxTabletWidth: 1200,
      builder: (context, orientation, screenType) => Observer(
        builder: (_) => MaterialApp.router(
          routerConfig: getIt<GoRouter>(),
          scaffoldMessengerKey: GlobalSnackbar.scaffoldMessengerKey,
          debugShowCheckedModeBanner: false,
          restorationScopeId: 'app',
          onGenerateTitle: (context) => AppStrings.appName,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: _theme.themeMode,
          scrollBehavior: const MaterialScrollBehavior().copyWith(
            dragDevices: {
              PointerDeviceKind.mouse,
              PointerDeviceKind.touch,
              PointerDeviceKind.stylus,
              PointerDeviceKind.trackpad,
              PointerDeviceKind.unknown,
            },
          ),
          builder: (context, child) => GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              resetInactivityTimer();
              FocusManager.instance.primaryFocus?.unfocus();
            },
            onPanDown: (_) => resetInactivityTimer(),
            child: ConnectivityBanner(
              statusStream: _connectivity.onStatusChange,
              initialStatus: _connectivity.check(),
              child: Observer(
                builder: (_) {
                  final isOffline = _offline.isOffline;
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
          ),
        ),
      ),
    );
  }
}
