import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_starter/core/config/app_config.dart';
import 'package:riverpod_starter/core/connectivity/connectivity_service.dart';
import 'package:riverpod_starter/core/connectivity/connectivity_status.dart';
import 'package:riverpod_starter/core/constants/app_features.dart';
import 'package:riverpod_starter/core/network/dio_client.dart';
import 'package:riverpod_starter/core/security/biometric_service.dart';
import 'package:riverpod_starter/core/security/security_service.dart';
import 'package:riverpod_starter/core/storage/session_storage.dart';
import 'package:riverpod_starter/feature/login/controllers/auth_controller.dart';

/// App-wide singletons. Override any of them in tests with
/// `ProviderContainer(overrides: [...])`.

final sessionStorageProvider = Provider<SessionStorage>(
  (ref) => SessionStorage(),
);

final biometricServiceProvider = Provider<BiometricService>(
  (ref) => BiometricService(storage: ref.watch(sessionStorageProvider)),
);

final securityServiceProvider = Provider<SecurityService>(
  (ref) => SecurityService(),
);

final connectivityServiceProvider = Provider<ConnectivityService>(
  (ref) => ConnectivityService(detectVpn: AppFeatures.enableVpnDetection),
);

final connectivityStatusProvider = StreamProvider<ConnectivityStatus>(
  (ref) => ref.watch(connectivityServiceProvider).onStatusChange,
);

final dioProvider = Provider<Dio>((ref) {
  return DioClient.create(
    storage: ref.watch(sessionStorageProvider),
    connectivity: ref.watch(connectivityServiceProvider),
    // Read lazily: only runs after a failed token refresh.
    onSessionExpired: () =>
        ref.read(authControllerProvider.notifier).onSessionExpired(),
  );
});

/// `true` → repositories use their offline (mock) implementation.
/// Starts from the flavor and can be toggled at runtime outside PROD.
final offlineModeStateProvider = NotifierProvider<OfflineModeNotifier, bool>(
  OfflineModeNotifier.new,
);

class OfflineModeNotifier extends Notifier<bool> {
  @override
  bool build() => AppConfig.instance.isOffline;

  void set(bool value) => state = value;
}
