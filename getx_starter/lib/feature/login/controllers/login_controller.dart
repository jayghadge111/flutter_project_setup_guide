import 'package:get/get.dart';
import 'package:getx_starter/core/constants/app_messages.dart';
import 'package:getx_starter/core/exceptions/error_logger.dart';
import 'package:getx_starter/feature/login/controllers/auth_controller.dart';
import 'package:getx_starter/feature/login/model/req_payload/login_req_payload.dart';
import 'package:getx_starter/feature/login/repositories/repo.dart';
import 'package:getx_starter/shared/utils/global_snackbar.dart';
import 'package:getx_starter/shared/widgets/app_dialogs.dart';

/// Handles the login form submission.
class LoginController extends GetxController {
  LoginController({
    required this._repository,
    required this._auth,
    required this._errorLogger,
  });

  final LoginRepository Function() _repository;
  final AuthController _auth;
  final ErrorLogger _errorLogger;

  final RxBool isLoading = false.obs;

  /// Last failure; shown as a dialog whenever it changes.
  final Rxn<Object> error = Rxn<Object>();

  @override
  void onReady() {
    super.onReady();
    ever<Object?>(error, (e) {
      final context = Get.context;
      if (e != null && context != null && context.mounted) {
        AppDialogs.showErrorFrom(context, e);
      }
    });
  }

  Future<void> login(LoginReqPayload payload) async {
    if (isLoading.value) return;
    isLoading.value = true;
    error.value = null;
    try {
      final user = await _repository().login(payload);
      _auth.setAuthenticated(user);
      GlobalSnackbar.showSuccess(AppMessages.loginSuccess);
    } catch (e, stackTrace) {
      _errorLogger.logError(e, stackTrace);
      error.value = e;
    } finally {
      isLoading.value = false;
    }
  }
}
