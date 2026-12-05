import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_starter/core/constants/app_messages.dart';
import 'package:riverpod_starter/core/providers/core_providers.dart';
import 'package:riverpod_starter/core/security/biometric_service.dart';
import 'package:riverpod_starter/feature/login/controllers/auth_controller.dart';
import 'package:riverpod_starter/shared/utils/global_snackbar.dart';

class BiometricSettings {
  const BiometricSettings({
    this.available = false,
    this.enabled = false,
    this.kind = BiometricKind.none,
  });

  final bool available;
  final bool enabled;
  final BiometricKind kind;
}

/// Device support and the user's biometric opt-in, for the settings toggle
/// and the lock screen icon.
final biometricControllerProvider =
    NotifierProvider<BiometricController, BiometricSettings>(
      BiometricController.new,
    );

class BiometricController extends Notifier<BiometricSettings> {
  BiometricService get _service => ref.read(biometricServiceProvider);

  @override
  BiometricSettings build() {
    // Re-read on login / logout: logout clears the opt-in.
    ref.watch(authControllerProvider.select((s) => s.status));
    refresh();
    return const BiometricSettings();
  }

  Future<void> refresh() async {
    final available = await _service.isAvailable();
    final kind = await _service.primaryKind();
    final enabled = available && await _service.isEnabled();
    if (ref.mounted) {
      state = BiometricSettings(
        available: available,
        enabled: enabled,
        kind: kind,
      );
    }
  }

  Future<void> setEnabled(bool value) async {
    try {
      final enabled = await _service.setEnabled(value);
      state = BiometricSettings(
        available: state.available,
        enabled: enabled,
        kind: state.kind,
      );
      if (enabled == value) {
        GlobalSnackbar.showSuccess(
          value ? AppMessages.biometricEnabled : AppMessages.biometricDisabled,
        );
      }
    } on BiometricException catch (e) {
      GlobalSnackbar.showError(e.message);
    }
  }
}
