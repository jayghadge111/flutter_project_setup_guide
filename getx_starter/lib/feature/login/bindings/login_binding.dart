import 'package:get/get.dart';
import 'package:getx_starter/core/bindings/app_bindings.dart';
import 'package:getx_starter/feature/login/controllers/login_controller.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LoginController>(
      () => LoginController(
        repository: loginRepository,
        auth: Get.find(),
        errorLogger: Get.find(),
      ),
    );
  }
}
