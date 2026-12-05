import 'package:mobx/mobx.dart';
import 'package:mobx_starter/core/constants/app_messages.dart';
import 'package:mobx_starter/core/security/biometric_service.dart';
import 'package:mobx_starter/feature/login/controllers/auth_store.dart';
import 'package:mobx_starter/shared/utils/global_snackbar.dart';

part 'biometric_store.g.dart';

/// Device support and the user's biometric opt-in, for the settings toggle
/// and the lock screen icon. Re-reads on every auth change (logout clears
/// the opt-in).
class BiometricStore = BiometricStoreBase with _$BiometricStore;

abstract class BiometricStoreBase with Store {
  BiometricStoreBase({required this.service, required AuthStore auth}) {
    reaction<Object>((_) => auth.status, (_) => refresh());
  }

  final BiometricService service;

  @observable
  bool available = false;

  @observable
  bool enabled = false;

  @observable
  BiometricKind kind = BiometricKind.none;

  @action
  Future<void> refresh() async {
    available = await service.isAvailable();
    kind = await service.primaryKind();
    enabled = available && await service.isEnabled();
  }

  @action
  Future<void> setEnabled(bool value) async {
    try {
      enabled = await service.setEnabled(value);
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
