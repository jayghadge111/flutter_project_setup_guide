import 'package:mobx/mobx.dart';
import 'package:mobx_starter/core/constants/app_messages.dart';
import 'package:mobx_starter/core/security/biometric_service.dart';
import 'package:mobx_starter/core/security/security_service.dart';
import 'package:mobx_starter/feature/login/model/auth_status.dart';
import 'package:mobx_starter/feature/login/model/res_payload/login_res_payload.dart';
import 'package:mobx_starter/feature/login/repositories/repo.dart';
import 'package:mobx_starter/shared/utils/global_snackbar.dart';

part 'auth_store.g.dart';

/// App-wide session state. The router reacts to [status] for redirects.
class AuthStore = AuthStoreBase with _$AuthStore;

abstract class AuthStoreBase with Store {
  AuthStoreBase({
    required this.repository,
    required this.securityService,
    required this.biometricService,
  });

  /// Resolved on every call so the offline / online switch is honoured.
  final LoginRepository Function() repository;
  final SecurityService securityService;
  final BiometricService biometricService;

  @observable
  AuthStatus status = AuthStatus.unknown;

  @observable
  LoginResPayload? user;

  @computed
  bool get isAuthenticated => status == AuthStatus.authenticated;

  /// Startup: device integrity check, then session restore.
  @action
  Future<void> initialize() async {
    if (await securityService.isDeviceCompromised()) {
      await SecurityService.logSecurityEvent('device_compromised', {});
      status = AuthStatus.compromised;
      return;
    }
    final restored = await repository().restoreSession();
    user = restored;
    if (restored == null) {
      status = AuthStatus.unauthenticated;
    } else if (await biometricService.isEnabled()) {
      status = AuthStatus.locked;
    } else {
      status = AuthStatus.authenticated;
    }
  }

  /// Biometric prompt on the lock screen. `false` = cancelled; throws
  /// `BiometricException` for errors the user should see.
  @action
  Future<bool> unlock() async {
    final ok = await biometricService.authenticate();
    if (ok && status == AuthStatus.locked) status = AuthStatus.authenticated;
    return ok;
  }

  @action
  void setAuthenticated(LoginResPayload value) {
    user = value;
    status = AuthStatus.authenticated;
  }

  @action
  Future<void> logout({String message = AppMessages.logoutSuccess}) async {
    await repository().logout();
    user = null;
    status = AuthStatus.unauthenticated;
    GlobalSnackbar.showInfo(message);
  }

  /// Called by `AuthInterceptor` when the token can no longer be refreshed.
  @action
  void onSessionExpired() {
    if (!isAuthenticated) return;
    user = null;
    status = AuthStatus.unauthenticated;
    GlobalSnackbar.showWarning(AppMessages.sessionExpired);
  }
}
