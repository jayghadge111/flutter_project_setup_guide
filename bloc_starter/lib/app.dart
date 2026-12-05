import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sizer/sizer.dart';
import 'package:bloc_starter/core/config/app_config.dart';
import 'package:bloc_starter/core/connectivity/connectivity_service.dart';
import 'package:bloc_starter/core/constants/app_features.dart';
import 'package:bloc_starter/core/constants/app_messages.dart';
import 'package:bloc_starter/core/constants/app_strings.dart';
import 'package:bloc_starter/core/di/injection.dart';
import 'package:bloc_starter/core/network/offline_mode_cubit.dart';
import 'package:bloc_starter/core/security/app_guard_mixin.dart';
import 'package:bloc_starter/core/theme/app_theme.dart';
import 'package:bloc_starter/core/theme/theme_cubit.dart';
import 'package:bloc_starter/feature/login/controllers/auth_cubit.dart';
import 'package:bloc_starter/feature/login/controllers/biometric_cubit.dart';
import 'package:bloc_starter/feature/login/model/auth_status.dart';
import 'package:bloc_starter/shared/utils/global_snackbar.dart';
import 'package:bloc_starter/shared/widgets/connectivity_banner.dart';

class StarterApp extends StatefulWidget {
  const StarterApp({super.key});

  @override
  State<StarterApp> createState() => _StarterAppState();
}

class _StarterAppState extends State<StarterApp>
    with WidgetsBindingObserver, AppGuardMixin<StarterApp> {
  final _authCubit = getIt<AuthCubit>();
  final _connectivity = getIt<ConnectivityService>();

  @override
  bool get shouldTrackInactivity =>
      _authCubit.state.status == AuthStatus.authenticated;

  @override
  void onInactivityTimeout() {
    // Force logout on inactivity; the router redirects to login.
    _authCubit.logout(message: AppMessages.inactivityLogout);
    debugPrint('🕒 Session timed out due to inactivity');
  }

  @override
  Widget build(BuildContext context) {
    // App-wide blocs live in get_it; expose them to the widget tree too.
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>.value(value: _authCubit),
        BlocProvider<ThemeCubit>.value(value: getIt<ThemeCubit>()),
        BlocProvider<OfflineModeCubit>.value(value: getIt<OfflineModeCubit>()),
        BlocProvider<BiometricCubit>.value(value: getIt<BiometricCubit>()),
      ],
      // Sizer gives `.w` / `.h` / `.sp` units (see core/responsive/sizer_ext);
      // it rebuilds on every window change, e.g. folding / unfolding.
      child: Sizer(
        maxTabletWidth: 1200,
        builder: (context, orientation, screenType) =>
            BlocBuilder<ThemeCubit, ThemeMode>(
              builder: (context, themeMode) => MaterialApp.router(
                routerConfig: getIt<GoRouter>(),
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
                    child: BlocBuilder<OfflineModeCubit, bool>(
                      builder: (context, isOffline) {
                        final label = isOffline
                            ? 'OFFLINE'
                            : AppConfig.instance.name;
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
      ),
    );
  }
}
