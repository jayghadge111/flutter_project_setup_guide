import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:riverpod_starter/core/constants/app_features.dart';
import 'package:riverpod_starter/core/constants/app_messages.dart';
import 'package:riverpod_starter/core/storage/session_storage.dart';

/// What the device offers, for icons and labels.
enum BiometricKind { face, fingerprint, iris, generic, none }

/// Biometric failure the user should be told about. A cancelled prompt is
/// *not* an error: [BiometricService.authenticate] just returns `false`.
class BiometricException implements Exception {
  BiometricException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Face ID / Touch ID / Android fingerprint & face, plus the user's opt-in.
///
/// Native setup (already done in this project):
/// * iOS — `NSFaceIDUsageDescription` in `ios/Runner/Info.plist`.
/// * Android — `MainActivity` extends `FlutterFragmentActivity` and
///   `USE_BIOMETRIC` is declared in `AndroidManifest.xml`.
class BiometricService {
  BiometricService({required this._storage, LocalAuthentication? auth})
    : _auth = auth ?? LocalAuthentication();

  final SessionStorage _storage;
  final LocalAuthentication _auth;

  /// Hardware present *and* at least one biometric enrolled.
  Future<bool> isAvailable() async {
    if (!AppFeatures.enableBiometricLogin) return false;
    try {
      final supported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      if (!supported || !canCheck) return false;
      return (await _auth.getAvailableBiometrics()).isNotEmpty;
    } on PlatformException {
      return false;
    } on LocalAuthException {
      return false;
    }
  }

  Future<BiometricKind> primaryKind() async {
    try {
      final types = await _auth.getAvailableBiometrics();
      if (types.contains(BiometricType.face)) return BiometricKind.face;
      if (types.contains(BiometricType.fingerprint)) {
        return BiometricKind.fingerprint;
      }
      if (types.contains(BiometricType.iris)) return BiometricKind.iris;
      return types.isEmpty ? BiometricKind.none : BiometricKind.generic;
    } catch (_) {
      return BiometricKind.none;
    }
  }

  /// Shows the system prompt. `true` = verified, `false` = cancelled.
  /// Throws [BiometricException] for lockout / not enrolled / unavailable.
  Future<bool> authenticate({
    String reason = AppMessages.biometricReason,
  }) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
    } on LocalAuthException catch (e) {
      switch (e.code) {
        case LocalAuthExceptionCode.userCanceled:
        case LocalAuthExceptionCode.systemCanceled:
        case LocalAuthExceptionCode.timeout:
        case LocalAuthExceptionCode.authInProgress:
          return false;
        case LocalAuthExceptionCode.noBiometricsEnrolled:
        case LocalAuthExceptionCode.noCredentialsSet:
          throw BiometricException(AppMessages.biometricNotEnrolled);
        case LocalAuthExceptionCode.noBiometricHardware:
        case LocalAuthExceptionCode.uiUnavailable:
          throw BiometricException(AppMessages.biometricUnavailable);
        default:
          final text = '${e.code.name} ${e.description ?? ''}'.toLowerCase();
          throw BiometricException(
            text.contains('lock')
                ? AppMessages.biometricLockedOut
                : AppMessages.biometricFailed,
          );
      }
    } on PlatformException {
      throw BiometricException(AppMessages.biometricUnavailable);
    }
  }

  /// Whether the signed-in user opted in.
  Future<bool> isEnabled() async =>
      await _storage.readBiometricEnabled() && await isAvailable();

  /// Turning on requires a successful prompt first. Returns the new value.
  Future<bool> setEnabled(bool enabled) async {
    if (enabled) {
      if (!await isAvailable()) {
        throw BiometricException(AppMessages.biometricUnavailable);
      }
      final ok = await authenticate(reason: AppMessages.biometricEnableReason);
      if (!ok) return false;
    }
    await _storage.saveBiometricEnabled(enabled);
    return enabled;
  }
}
