import 'package:get/get.dart';
import 'package:getx_starter/core/config/app_config.dart';

/// `true` → repositories use their offline (mock) implementation.
/// Starts from the flavor and can be toggled at runtime outside PROD.
class OfflineModeController extends GetxController {
  final RxBool isOffline = AppConfig.instance.isOffline.obs;

  void set(bool value) => isOffline.value = value;
}
