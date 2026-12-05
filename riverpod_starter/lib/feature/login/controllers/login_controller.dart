import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_starter/core/constants/app_messages.dart';
import 'package:riverpod_starter/feature/login/controllers/auth_controller.dart';
import 'package:riverpod_starter/feature/login/model/req_payload/login_req_payload.dart';
import 'package:riverpod_starter/feature/login/repositories/repo.dart';
import 'package:riverpod_starter/shared/utils/global_snackbar.dart';

/// Submission state of the login form: `data` (idle / done), `loading`, or
/// `error` — the view listens for errors to show a dialog.
final loginControllerProvider =
    NotifierProvider.autoDispose<LoginController, AsyncValue<void>>(
      LoginController.new,
    );

class LoginController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> login(LoginReqPayload payload) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => ref.read(loginRepositoryProvider).login(payload),
    );
    if (!ref.mounted) return;

    if (result case AsyncData(:final value)) {
      ref.read(authControllerProvider.notifier).setAuthenticated(value);
      GlobalSnackbar.showSuccess(AppMessages.loginSuccess);
      state = const AsyncData(null);
    } else if (result case AsyncError(:final error, :final stackTrace)) {
      state = AsyncError(error, stackTrace);
    }
  }
}
