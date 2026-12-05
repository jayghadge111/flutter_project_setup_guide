import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_starter/core/constants/app_messages.dart';
import 'package:riverpod_starter/core/providers/core_providers.dart';
import 'package:riverpod_starter/core/security/security_service.dart';
import 'package:riverpod_starter/feature/login/model/auth_status.dart';
import 'package:riverpod_starter/feature/login/model/res_payload/login_res_payload.dart';
import 'package:riverpod_starter/feature/login/repositories/repo.dart';
import 'package:riverpod_starter/shared/utils/global_snackbar.dart';

class AuthState {
  const AuthState({required this.status, this.user});

  const AuthState.unknown() : this(status: AuthStatus.unknown);

  final AuthStatus status;
  final LoginResPayload? user;
}

/// App-wide session state. The router listens to it for redirects.
final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    Future.microtask(_initialize);
    return const AuthState.unknown();
  }

  /// Startup: device integrity check, then session restore.
  Future<void> _initialize() async {
    final compromised = await ref
        .read(securityServiceProvider)
        .isDeviceCompromised();
    if (compromised) {
      await SecurityService.logSecurityEvent('device_compromised', {});
      state = const AuthState(status: AuthStatus.compromised);
      return;
    }

    final user = await ref.read(loginRepositoryProvider).restoreSession();
    if (user == null) {
      state = const AuthState(status: AuthStatus.unauthenticated);
    } else if (await ref.read(biometricServiceProvider).isEnabled()) {
      state = AuthState(status: AuthStatus.locked, user: user);
    } else {
      state = AuthState(status: AuthStatus.authenticated, user: user);
    }
  }

  /// Biometric prompt on the lock screen. `false` = cancelled; throws
  /// `BiometricException` for errors the user should see.
  Future<bool> unlock() async {
    final ok = await ref.read(biometricServiceProvider).authenticate();
    if (ok && state.status == AuthStatus.locked) {
      state = AuthState(status: AuthStatus.authenticated, user: state.user);
    }
    return ok;
  }

  void setAuthenticated(LoginResPayload user) =>
      state = AuthState(status: AuthStatus.authenticated, user: user);

  Future<void> logout({String message = AppMessages.logoutSuccess}) async {
    await ref.read(loginRepositoryProvider).logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
    GlobalSnackbar.showInfo(message);
  }

  /// Called by `AuthInterceptor` when the token can no longer be refreshed.
  void onSessionExpired() {
    if (state.status != AuthStatus.authenticated) return;
    state = const AuthState(status: AuthStatus.unauthenticated);
    GlobalSnackbar.showWarning(AppMessages.sessionExpired);
  }
}
