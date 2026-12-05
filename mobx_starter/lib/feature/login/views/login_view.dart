import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mobx/mobx.dart';
import 'package:mobx_starter/core/di/injection.dart';
import 'package:mobx_starter/feature/login/controllers/login_store.dart';
import 'package:mobx_starter/feature/login/views/component/login_form.dart';
import 'package:mobx_starter/feature/login/views/component/login_layout.dart';
import 'package:mobx_starter/shared/widgets/app_dialogs.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  // Page-scoped store.
  final LoginStore _store = LoginStore(
    repository: getIt(),
    auth: getIt(),
    errorLogger: getIt(),
  );
  late final ReactionDisposer _errorReaction;

  @override
  void initState() {
    super.initState();
    _errorReaction = reaction<Object?>((_) => _store.error, (error) {
      if (error != null && mounted) AppDialogs.showErrorFrom(context, error);
    });
  }

  @override
  void dispose() {
    _errorReaction();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LoginLayout(
      form: Observer(
        builder: (_) =>
            LoginForm(isLoading: _store.isLoading, onSubmit: _store.login),
      ),
    );
  }
}
