import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_starter/core/constants/app_messages.dart';
import 'package:bloc_starter/core/security/biometric_service.dart';
import 'package:bloc_starter/core/security/security_service.dart';
import 'package:bloc_starter/feature/login/controllers/auth_state.dart';
import 'package:bloc_starter/feature/login/model/auth_status.dart';
import 'package:bloc_starter/feature/login/model/res_payload/login_res_payload.dart';
import 'package:bloc_starter/feature/login/repositories/repo.dart';
import 'package:bloc_starter/shared/utils/global_snackbar.dart';

/// App-wide session state. The router listens to it for redirects.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required this._repository,
    required this._securityService,
    required this._biometricService,
  }) : super(const AuthState.unknown());

  /// Resolved on every call so the offline / online switch is honoured.
  final LoginRepository Function() _repository;
  final SecurityService _securityService;
  final BiometricService _biometricService;

  /// Startup: device integrity check, then session restore.
  Future<void> initialize() async {
    if (await _securityService.isDeviceCompromised()) {
      await SecurityService.logSecurityEvent('device_compromised', {});
      emit(const AuthState(status: AuthStatus.compromised));
      return;
    }
    final user = await _repository().restoreSession();
    if (user == null) {
      emit(const AuthState(status: AuthStatus.unauthenticated));
    } else if (await _biometricService.isEnabled()) {
      emit(AuthState(status: AuthStatus.locked, user: user));
    } else {
      emit(AuthState(status: AuthStatus.authenticated, user: user));
    }
  }

  /// Biometric prompt on the lock screen. `false` = cancelled; throws
  /// `BiometricException` for errors the user should see.
  Future<bool> unlock() async {
    final ok = await _biometricService.authenticate();
    if (ok && state.status == AuthStatus.locked) {
      emit(AuthState(status: AuthStatus.authenticated, user: state.user));
    }
    return ok;
  }

  void setAuthenticated(LoginResPayload user) =>
      emit(AuthState(status: AuthStatus.authenticated, user: user));

  Future<void> logout({String message = AppMessages.logoutSuccess}) async {
    await _repository().logout();
    emit(const AuthState(status: AuthStatus.unauthenticated));
    GlobalSnackbar.showInfo(message);
  }

  /// Called by `AuthInterceptor` when the token can no longer be refreshed.
  void onSessionExpired() {
    if (state.status != AuthStatus.authenticated) return;
    emit(const AuthState(status: AuthStatus.unauthenticated));
    GlobalSnackbar.showWarning(AppMessages.sessionExpired);
  }
}
