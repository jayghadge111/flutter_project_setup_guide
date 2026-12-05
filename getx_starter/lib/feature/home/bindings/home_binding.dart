import 'package:get/get.dart';
import 'package:getx_starter/core/bindings/app_bindings.dart';
import 'package:getx_starter/feature/home/controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(
      () => HomeController(repository: homeRepository, errorLogger: Get.find()),
    );
  }
}
