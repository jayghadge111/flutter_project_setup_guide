import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_starter/feature/login/controllers/login_controller.dart';
import 'package:riverpod_starter/feature/login/views/component/login_form.dart';
import 'package:riverpod_starter/feature/login/views/component/login_layout.dart';
import 'package:riverpod_starter/shared/widgets/app_dialogs.dart';

class LoginView extends ConsumerWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(loginControllerProvider, (previous, next) {
      if (next case AsyncError(:final error)) {
        AppDialogs.showErrorFrom(context, error);
      }
    });

    return LoginLayout(
      form: LoginForm(
        isLoading: ref.watch(loginControllerProvider).isLoading,
        onSubmit: (payload) =>
            ref.read(loginControllerProvider.notifier).login(payload),
      ),
    );
  }
}
