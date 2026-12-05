import 'package:get/get.dart';
import 'package:getx_starter/feature/login/controllers/lock_controller.dart';

class LockBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LockController>(() => LockController(auth: Get.find()));
  }
}
