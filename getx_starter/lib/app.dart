import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_starter/core/config/app_config.dart';
import 'package:getx_starter/core/connectivity/connectivity_service.dart';
import 'package:getx_starter/core/constants/app_features.dart';
import 'package:getx_starter/core/constants/app_messages.dart';
import 'package:getx_starter/core/constants/app_strings.dart';
import 'package:getx_starter/core/network/offline_mode_controller.dart';
import 'package:getx_starter/core/routing/app_pages.dart';
import 'package:getx_starter/core/security/app_guard_mixin.dart';
import 'package:getx_starter/core/theme/app_theme.dart';
import 'package:getx_starter/core/theme/theme_controller.dart';
import 'package:getx_starter/feature/login/controllers/auth_controller.dart';
import 'package:getx_starter/feature/login/model/auth_status.dart';
import 'package:getx_starter/shared/utils/global_snackbar.dart';
import 'package:getx_starter/shared/widgets/connectivity_banner.dart';
import 'package:sizer/sizer.dart';

/// `GetMaterialApp` with GetX routing: pages, bindings and the auth guard
/// live in `core/routing/app_pages.dart`; `AuthController` moves the user
/// between splash / lock / login / home as the session changes.
class StarterApp extends StatefulWidget {
  const StarterApp({super.key});

  @override
  State<StarterApp> createState() => _StarterAppState();
}

class _StarterAppState extends State<StarterApp>
    with WidgetsBindingObserver, AppGuardMixin<StarterApp> {
  final AuthController _auth = Get.find();
  final ThemeController _theme = Get.find();
  final OfflineModeController _offline = Get.find();
  final ConnectivityService _connectivity = Get.find();

  @override
  bool get shouldTrackInactivity =>
      _auth.status.value == AuthStatus.authenticated;

  @override
  void onInactivityTimeout() {
    // Force logout on inactivity; AuthController navigates to login.
    _auth.logout(message: AppMessages.inactivityLogout);
    debugPrint('🕒 Session timed out due to inactivity');
  }

  @override
  Widget build(BuildContext context) {
    // Sizer gives `.w` / `.h` / `.sp` units (see core/responsive/sizer_ext);
    // it rebuilds on every window change, e.g. folding / unfolding.
    return Sizer(
      maxTabletWidth: 1200,
      builder: (context, orientation, screenType) => Obx(
        () => GetMaterialApp(
          initialRoute: AppPages.initial,
          getPages: AppPages.pages,
          onReady: _auth.startNavigation,
          defaultTransition: Transition.cupertino,
          scaffoldMessengerKey: GlobalSnackbar.scaffoldMessengerKey,
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (context) => AppStrings.appName,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: _theme.themeMode.value,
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
              child: Obx(() {
                final isOffline = _offline.isOffline.value;
                final label = isOffline ? 'OFFLINE' : AppConfig.instance.name;
                return AppFeatures.showEnvironmentBanner || isOffline
                    ? Banner(
                        message: label,
                        location: BannerLocation.topEnd,
                        child: child!,
                      )
                    : child!;
              }),
            ),
          ),
        ),
      ),
    );
  }
}
