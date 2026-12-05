import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_starter/core/di/injection.dart';
import 'package:bloc_starter/feature/login/controllers/login_bloc.dart';
import 'package:bloc_starter/feature/login/controllers/login_event.dart';
import 'package:bloc_starter/feature/login/controllers/login_state.dart';
import 'package:bloc_starter/feature/login/views/component/login_form.dart';
import 'package:bloc_starter/feature/login/views/component/login_layout.dart';
import 'package:bloc_starter/shared/widgets/app_dialogs.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginBloc(repository: getIt(), authCubit: getIt()),
      child: LoginLayout(
        form: BlocConsumer<LoginBloc, LoginState>(
          listener: (context, state) {
            if (state is LoginFailure) {
              AppDialogs.showErrorFrom(context, state.error);
            }
          },
          builder: (context, state) => LoginForm(
            isLoading: state is LoginLoading,
            onSubmit: (payload) =>
                context.read<LoginBloc>().add(LoginSubmitted(payload)),
          ),
        ),
      ),
    );
  }
}
