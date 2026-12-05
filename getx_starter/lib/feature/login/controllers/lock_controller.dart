import 'package:get/get.dart';
import 'package:getx_starter/core/security/biometric_service.dart';
import 'package:getx_starter/feature/login/controllers/auth_controller.dart';
import 'package:getx_starter/shared/widgets/app_dialogs.dart';

/// Lock screen: prompts for biometrics as soon as the page is shown.
class LockController extends GetxController {
  LockController({required this._auth});

  final AuthController _auth;
  final RxBool isBusy = false.obs;

  @override
  void onReady() {
    super.onReady();
    unlock();
  }

  Future<void> unlock() async {
    if (isBusy.value) return;
    isBusy.value = true;
    try {
      await _auth.unlock();
    } on BiometricException catch (e) {
      final context = Get.context;
      if (context != null && context.mounted) {
        await AppDialogs.showError(
          context,
          title: 'Unlock failed',
          message: e.message,
        );
      }
    } finally {
      isBusy.value = false;
    }
  }

  void usePassword() => _auth.logout();
}
