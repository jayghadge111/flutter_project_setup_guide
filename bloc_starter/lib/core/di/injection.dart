import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:bloc_starter/core/connectivity/connectivity_service.dart';
import 'package:bloc_starter/core/constants/app_features.dart';
import 'package:bloc_starter/core/exceptions/error_logger.dart';
import 'package:bloc_starter/core/network/dio_client.dart';
import 'package:bloc_starter/core/network/offline_mode_cubit.dart';
import 'package:bloc_starter/core/routing/app_router.dart';
import 'package:bloc_starter/core/routing/go_router_refresh_stream.dart';
import 'package:bloc_starter/core/security/biometric_service.dart';
import 'package:bloc_starter/core/security/security_service.dart';
import 'package:bloc_starter/core/storage/session_storage.dart';
import 'package:bloc_starter/core/theme/theme_cubit.dart';
import 'package:bloc_starter/feature/home/repositories/offline_repo.dart';
import 'package:bloc_starter/feature/home/repositories/online_repo.dart';
import 'package:bloc_starter/feature/home/repositories/repo.dart';
import 'package:bloc_starter/feature/login/controllers/auth_cubit.dart';
import 'package:bloc_starter/feature/login/controllers/biometric_cubit.dart';
import 'package:bloc_starter/feature/login/repositories/offline_repo.dart';
import 'package:bloc_starter/feature/login/repositories/online_repo.dart';
import 'package:bloc_starter/feature/login/repositories/repo.dart';

final GetIt getIt = GetIt.instance;

/// Registers every dependency. Called once from `bootstrap()`.
///
/// Repositories are *factories*: each lookup checks [OfflineModeCubit] and
/// returns the offline or online implementation, so toggling offline mode
/// at runtime takes effect on the next call.
Future<void> configureDependencies() async {
  // ---- Core ----
  getIt
    ..registerLazySingleton<ErrorLogger>(ErrorLogger.new)
    ..registerLazySingleton<SessionStorage>(SessionStorage.new)
    ..registerLazySingleton<SecurityService>(SecurityService.new)
    ..registerLazySingleton<BiometricService>(
      () => BiometricService(storage: getIt()),
    )
    ..registerLazySingleton<ConnectivityService>(
      () => ConnectivityService(detectVpn: AppFeatures.enableVpnDetection),
    )
    ..registerLazySingleton<OfflineModeCubit>(OfflineModeCubit.new)
    ..registerLazySingleton<ThemeCubit>(() => ThemeCubit(getIt())..restore())
    ..registerLazySingleton<Dio>(
      () => DioClient.create(
        storage: getIt(),
        connectivity: getIt(),
        onSessionExpired: () => getIt<AuthCubit>().onSessionExpired(),
      ),
    );

  // ---- Repositories ----
  getIt
    ..registerFactory<LoginRepository>(
      () => getIt<OfflineModeCubit>().state
          ? OfflineLoginRepository(storage: getIt())
          : OnlineLoginRepository(getIt(), storage: getIt()),
    )
    ..registerFactory<HomeRepository>(
      () => getIt<OfflineModeCubit>().state
          ? OfflineHomeRepository(storage: getIt())
          : OnlineHomeRepository(getIt()),
    );

  // ---- App-wide blocs ----
  getIt
    ..registerLazySingleton<AuthCubit>(
      () => AuthCubit(
        repository: () => getIt<LoginRepository>(),
        securityService: getIt(),
        biometricService: getIt(),
      )..initialize(),
    )
    ..registerLazySingleton<BiometricCubit>(
      () => BiometricCubit(service: getIt(), authCubit: getIt())..refresh(),
    );

  // ---- Router ----
  getIt.registerLazySingleton<GoRouter>(() {
    final auth = getIt<AuthCubit>();
    return createAppRouter(
      refreshListenable: GoRouterRefreshStream(auth.stream),
      authStatus: () => auth.state.status,
    );
  });
}
