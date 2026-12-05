import 'package:get/get.dart';
import 'package:getx_starter/core/constants/app_messages.dart';
import 'package:getx_starter/core/routing/auth_middleware.dart';
import 'package:getx_starter/core/security/biometric_service.dart';
import 'package:getx_starter/core/security/security_service.dart';
import 'package:getx_starter/feature/login/model/auth_status.dart';
import 'package:getx_starter/feature/login/model/res_payload/login_res_payload.dart';
import 'package:getx_starter/feature/login/repositories/repo.dart';
import 'package:getx_starter/shared/utils/global_snackbar.dart';

/// App-wide session state. Navigation follows [status]: see
/// [startNavigation].
class AuthController extends GetxController {
  AuthController({
    required this._repository,
    required this._securityService,
    required this._biometricService,
  });

  /// Resolved on every call so the offline / online switch is honoured.
  final LoginRepository Function() _repository;
  final SecurityService _securityService;
  final BiometricService _biometricService;

  final Rx<AuthStatus> status = AuthStatus.unknown.obs;
  final Rxn<LoginResPayload> user = Rxn<LoginResPayload>();

  Worker? _navigationWorker;

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  /// Called from `GetMaterialApp.onReady`, once the navigator exists:
  /// every status change replaces the stack with that status's page.
  void startNavigation() {
    _navigationWorker ??= ever<AuthStatus>(status, _navigate);
    _navigate(status.value);
  }

  void _navigate(AuthStatus value) {
    if (value == AuthStatus.unknown) return;
    final target = routeForStatus(value);
    if (Get.currentRoute != target) Get.offAllNamed<void>(target);
  }

  /// Startup: device integrity check, then session restore.
  Future<void> _initialize() async {
    if (await _securityService.isDeviceCompromised()) {
      await SecurityService.logSecurityEvent('device_compromised', {});
      status.value = AuthStatus.compromised;
      return;
    }
    final restored = await _repository().restoreSession();
    user.value = restored;
    if (restored == null) {
      status.value = AuthStatus.unauthenticated;
    } else if (await _biometricService.isEnabled()) {
      status.value = AuthStatus.locked;
    } else {
      status.value = AuthStatus.authenticated;
    }
  }

  /// Biometric prompt on the lock screen. `false` = cancelled; throws
  /// `BiometricException` for errors the user should see.
  Future<bool> unlock() async {
    final ok = await _biometricService.authenticate();
    if (ok && status.value == AuthStatus.locked) {
      status.value = AuthStatus.authenticated;
    }
    return ok;
  }

  void setAuthenticated(LoginResPayload value) {
    user.value = value;
    status.value = AuthStatus.authenticated;
  }

  Future<void> logout({String message = AppMessages.logoutSuccess}) async {
    await _repository().logout();
    user.value = null;
    status.value = AuthStatus.unauthenticated;
    GlobalSnackbar.showInfo(message);
  }

  /// Called by `AuthInterceptor` when the token can no longer be refreshed.
  void onSessionExpired() {
    if (status.value != AuthStatus.authenticated) return;
    user.value = null;
    status.value = AuthStatus.unauthenticated;
    GlobalSnackbar.showWarning(AppMessages.sessionExpired);
  }

  @override
  void onClose() {
    _navigationWorker?.dispose();
    super.onClose();
  }
}
