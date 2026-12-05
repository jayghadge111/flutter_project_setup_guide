import 'package:get/get.dart';
import 'package:getx_starter/core/constants/app_messages.dart';
import 'package:getx_starter/core/security/biometric_service.dart';
import 'package:getx_starter/feature/login/controllers/auth_controller.dart';
import 'package:getx_starter/shared/utils/global_snackbar.dart';

/// Device support and the user's biometric opt-in, for the settings toggle
/// and the lock screen icon. Re-reads on every auth change (logout clears
/// the opt-in).
class BiometricController extends GetxController {
  BiometricController({required this._service, required this._auth});

  final BiometricService _service;
  final AuthController _auth;

  final RxBool available = false.obs;
  final RxBool enabled = false.obs;
  final Rx<BiometricKind> kind = BiometricKind.none.obs;

  @override
  void onInit() {
    super.onInit();
    ever(_auth.status, (_) => refreshState());
    refreshState();
  }

  Future<void> refreshState() async {
    available.value = await _service.isAvailable();
    kind.value = await _service.primaryKind();
    enabled.value = available.value && await _service.isEnabled();
  }

  Future<void> setEnabled(bool value) async {
    try {
      enabled.value = await _service.setEnabled(value);
      if (enabled.value == value) {
        GlobalSnackbar.showSuccess(
          value ? AppMessages.biometricEnabled : AppMessages.biometricDisabled,
        );
      }
    } on BiometricException catch (e) {
      GlobalSnackbar.showError(e.message);
    }
  }
}
