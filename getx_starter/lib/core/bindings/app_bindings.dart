import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:getx_starter/core/connectivity/connectivity_service.dart';
import 'package:getx_starter/core/constants/app_features.dart';
import 'package:getx_starter/core/exceptions/error_logger.dart';
import 'package:getx_starter/core/network/dio_client.dart';
import 'package:getx_starter/core/network/offline_mode_controller.dart';
import 'package:getx_starter/core/security/biometric_service.dart';
import 'package:getx_starter/core/security/security_service.dart';
import 'package:getx_starter/core/storage/session_storage.dart';
import 'package:getx_starter/core/theme/theme_controller.dart';
import 'package:getx_starter/feature/home/repositories/offline_repo.dart';
import 'package:getx_starter/feature/home/repositories/online_repo.dart';
import 'package:getx_starter/feature/home/repositories/repo.dart';
import 'package:getx_starter/feature/login/controllers/auth_controller.dart';
import 'package:getx_starter/feature/login/controllers/biometric_controller.dart';
import 'package:getx_starter/feature/login/repositories/offline_repo.dart';
import 'package:getx_starter/feature/login/repositories/online_repo.dart';
import 'package:getx_starter/feature/login/repositories/repo.dart';

/// App-wide dependencies, registered once from `bootstrap()`.
class AppBindings extends Bindings {
  @override
  void dependencies() {
    // ---- Core ----
    Get.put<ErrorLogger>(ErrorLogger(), permanent: true);
    final storage = Get.put<SessionStorage>(SessionStorage(), permanent: true);
    Get.put<SecurityService>(SecurityService(), permanent: true);
    Get.put<ConnectivityService>(
      ConnectivityService(detectVpn: AppFeatures.enableVpnDetection),
      permanent: true,
    );
    Get.put<OfflineModeController>(OfflineModeController(), permanent: true);
    Get.put<ThemeController>(ThemeController(storage), permanent: true);
    Get.put<Dio>(
      DioClient.create(
        storage: storage,
        connectivity: Get.find(),
        onSessionExpired: () => Get.find<AuthController>().onSessionExpired(),
      ),
      permanent: true,
    );

    final biometricService = Get.put<BiometricService>(
      BiometricService(storage: storage),
      permanent: true,
    );

    // ---- App-wide controllers ----
    final auth = Get.put<AuthController>(
      AuthController(
        repository: loginRepository,
        securityService: Get.find(),
        biometricService: biometricService,
      ),
      permanent: true,
    );
    Get.put<BiometricController>(
      BiometricController(service: biometricService, auth: auth),
      permanent: true,
    );
    // Page controllers are registered by each page's binding (app_pages.dart).
  }
}

/// Repository resolvers: checked on every call so toggling offline mode at
/// runtime takes effect immediately.
LoginRepository loginRepository() => _isOffline
    ? OfflineLoginRepository(storage: Get.find())
    : OnlineLoginRepository(Get.find(), storage: Get.find());

HomeRepository homeRepository() => _isOffline
    ? OfflineHomeRepository(storage: Get.find())
    : OnlineHomeRepository(Get.find());

bool get _isOffline => Get.find<OfflineModeController>().isOffline.value;
