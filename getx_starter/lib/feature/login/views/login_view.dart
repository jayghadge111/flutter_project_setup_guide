import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_starter/feature/login/controllers/login_controller.dart';
import 'package:getx_starter/feature/login/views/component/login_form.dart';
import 'package:getx_starter/feature/login/views/component/login_layout.dart';

/// Controller comes from `LoginBinding` and is disposed with the route.
class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return LoginLayout(
      form: Obx(
        () => LoginForm(
          isLoading: controller.isLoading.value,
          onSubmit: controller.login,
        ),
      ),
    );
  }
}
