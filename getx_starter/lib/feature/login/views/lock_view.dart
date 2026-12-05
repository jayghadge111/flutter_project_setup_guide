import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_starter/feature/login/controllers/biometric_controller.dart';
import 'package:getx_starter/feature/login/controllers/lock_controller.dart';
import 'package:getx_starter/feature/login/views/component/biometric_lock_panel.dart';

/// Shown on launch when a session exists and biometric unlock is on.
class LockView extends GetView<LockController> {
  const LockView({super.key});

  @override
  Widget build(BuildContext context) {
    final biometric = Get.find<BiometricController>();
    return Obx(
      () => BiometricLockPanel(
        kind: biometric.kind.value,
        isBusy: controller.isBusy.value,
        onUnlock: controller.unlock,
        onUsePassword: controller.usePassword,
      ),
    );
  }
}
