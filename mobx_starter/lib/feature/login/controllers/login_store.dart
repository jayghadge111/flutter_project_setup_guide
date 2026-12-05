import 'package:mobx/mobx.dart';
import 'package:mobx_starter/core/constants/app_messages.dart';
import 'package:mobx_starter/core/exceptions/error_logger.dart';
import 'package:mobx_starter/feature/login/controllers/auth_store.dart';
import 'package:mobx_starter/feature/login/model/req_payload/login_req_payload.dart';
import 'package:mobx_starter/feature/login/repositories/repo.dart';
import 'package:mobx_starter/shared/utils/global_snackbar.dart';

part 'login_store.g.dart';

/// Handles the login form submission.
class LoginStore = LoginStoreBase with _$LoginStore;

abstract class LoginStoreBase with Store {
  LoginStoreBase({
    required this.repository,
    required this.auth,
    required this.errorLogger,
  });

  final LoginRepository repository;
  final AuthStore auth;
  final ErrorLogger errorLogger;

  @observable
  bool isLoading = false;

  /// Last failure; the view reacts to it with a dialog.
  @observable
  Object? error;

  @action
  Future<void> login(LoginReqPayload payload) async {
    if (isLoading) return;
    isLoading = true;
    error = null;
    try {
      final user = await repository.login(payload);
      auth.setAuthenticated(user);
      GlobalSnackbar.showSuccess(AppMessages.loginSuccess);
    } catch (e, stackTrace) {
      errorLogger.logError(e, stackTrace);
      error = e;
    } finally {
      isLoading = false;
    }
  }
}
