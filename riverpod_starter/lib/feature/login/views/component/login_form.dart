import 'package:flutter/material.dart';
import 'package:riverpod_starter/core/config/app_config.dart';
import 'package:riverpod_starter/core/constants/app_constants.dart';
import 'package:riverpod_starter/core/constants/app_strings.dart';
import 'package:riverpod_starter/feature/login/model/req_payload/login_req_payload.dart';
import 'package:riverpod_starter/feature/login/views/component/demo_credentials_card.dart';
import 'package:riverpod_starter/shared/utils/validators.dart';
import 'package:riverpod_starter/shared/widgets/app_button.dart';
import 'package:riverpod_starter/shared/widgets/app_text_field.dart';

/// Username / password form. Knows nothing about state management: the
/// view passes [isLoading] in and gets a [LoginReqPayload] out.
class LoginForm extends StatefulWidget {
  const LoginForm({super.key, required this.isLoading, required this.onSubmit});

  final bool isLoading;
  final ValueChanged<LoginReqPayload> onSubmit;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.onSubmit(
      LoginReqPayload(
        username: _username.text,
        password: _password.text,
        expiresInMins: AppConstants.tokenExpiryMins,
      ),
    );
  }

  void _fillDemo() {
    _username.text = AppConstants.demoUsername;
    _password.text = AppConstants.demoPassword;
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: AppStrings.username,
              hint: AppStrings.usernameHint,
              controller: _username,
              prefixIcon: Icons.person_outline_rounded,
              enabled: !widget.isLoading,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              validator: Validators.required,
            ),
            const SizedBox(height: 20),
            AppTextField(
              label: AppStrings.password,
              hint: AppStrings.passwordHint,
              controller: _password,
              prefixIcon: Icons.lock_outline_rounded,
              isPassword: true,
              enabled: !widget.isLoading,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onSubmitted: (_) => _submit(),
              validator: Validators.minLength(AppConstants.minPasswordLength),
            ),
            const SizedBox(height: 28),
            AppButton(
              label: AppStrings.login,
              isLoading: widget.isLoading,
              onPressed: _submit,
            ),
            if (!AppConfig.instance.isProduction) ...[
              const SizedBox(height: 24),
              DemoCredentialsCard(onTap: _fillDemo),
            ],
          ],
        ),
      ),
    );
  }
}
