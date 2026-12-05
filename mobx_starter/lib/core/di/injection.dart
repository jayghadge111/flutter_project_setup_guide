import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mobx_starter/core/connectivity/connectivity_service.dart';
import 'package:mobx_starter/core/constants/app_features.dart';
import 'package:mobx_starter/core/exceptions/error_logger.dart';
import 'package:mobx_starter/core/network/dio_client.dart';
import 'package:mobx_starter/core/network/offline_mode_store.dart';
import 'package:mobx_starter/core/routing/app_router.dart';
import 'package:mobx_starter/core/routing/reaction_listenable.dart';
import 'package:mobx_starter/core/security/biometric_service.dart';
import 'package:mobx_starter/core/security/security_service.dart';
import 'package:mobx_starter/core/storage/session_storage.dart';
import 'package:mobx_starter/core/theme/theme_store.dart';
import 'package:mobx_starter/feature/home/repositories/offline_repo.dart';
import 'package:mobx_starter/feature/home/repositories/online_repo.dart';
import 'package:mobx_starter/feature/home/repositories/repo.dart';
import 'package:mobx_starter/feature/login/controllers/auth_store.dart';
import 'package:mobx_starter/feature/login/controllers/biometric_store.dart';
import 'package:mobx_starter/feature/login/repositories/offline_repo.dart';
import 'package:mobx_starter/feature/login/repositories/online_repo.dart';
import 'package:mobx_starter/feature/login/repositories/repo.dart';

final GetIt getIt = GetIt.instance;

/// Registers every dependency. Called once from `bootstrap()`.
///
/// Repositories are *factories*: each lookup checks [OfflineModeStore] and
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
    ..registerLazySingleton<OfflineModeStore>(OfflineModeStore.new)
    ..registerLazySingleton<ThemeStore>(() => ThemeStore(getIt())..restore())
    ..registerLazySingleton<Dio>(
      () => DioClient.create(
        storage: getIt(),
        connectivity: getIt(),
        onSessionExpired: () => getIt<AuthStore>().onSessionExpired(),
      ),
    );

  // ---- Repositories ----
  getIt
    ..registerFactory<LoginRepository>(
      () => getIt<OfflineModeStore>().isOffline
          ? OfflineLoginRepository(storage: getIt())
          : OnlineLoginRepository(getIt(), storage: getIt()),
    )
    ..registerFactory<HomeRepository>(
      () => getIt<OfflineModeStore>().isOffline
          ? OfflineHomeRepository(storage: getIt())
          : OnlineHomeRepository(getIt()),
    );

  // ---- App-wide stores ----
  getIt
    ..registerLazySingleton<AuthStore>(
      () => AuthStore(
        repository: () => getIt<LoginRepository>(),
        securityService: getIt(),
        biometricService: getIt(),
      )..initialize(),
    )
    ..registerLazySingleton<BiometricStore>(
      () => BiometricStore(service: getIt(), auth: getIt())..refresh(),
    );

  // ---- Router ----
  getIt.registerLazySingleton<GoRouter>(() {
    final auth = getIt<AuthStore>();
    return createAppRouter(
      refreshListenable: ReactionListenable(() => auth.status),
      authStatus: () => auth.status,
    );
  });
}
