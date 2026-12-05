import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_starter/core/constants/app_messages.dart';
import 'package:getx_starter/core/constants/app_strings.dart';
import 'package:getx_starter/core/network/offline_mode_controller.dart';
import 'package:getx_starter/core/theme/theme_controller.dart';
import 'package:getx_starter/feature/home/controllers/home_controller.dart';
import 'package:getx_starter/feature/home/views/component/home_layout.dart';
import 'package:getx_starter/feature/home/views/component/profile_card.dart';
import 'package:getx_starter/feature/home/views/component/settings_card.dart';
import 'package:getx_starter/feature/home/views/component/widget_showcase_card.dart';
import 'package:getx_starter/feature/login/controllers/auth_controller.dart';
import 'package:getx_starter/feature/login/controllers/biometric_controller.dart';
import 'package:getx_starter/shared/widgets/app_button.dart';
import 'package:getx_starter/shared/widgets/app_dialogs.dart';
import 'package:getx_starter/shared/widgets/app_loader.dart';
import 'package:getx_starter/shared/widgets/state_views.dart';

/// Controller comes from `HomeBinding` and is disposed with the route.
class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  Future<void> _logout(BuildContext context) async {
    final confirmed = await AppDialogs.showConfirm(
      context,
      title: AppStrings.logout,
      message: AppMessages.logoutConfirm,
      confirmLabel: AppStrings.logout,
      isDestructive: true,
    );
    if (confirmed ?? false) await Get.find<AuthController>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Get.find<ThemeController>();
    final offline = Get.find<OfflineModeController>();
    final biometric = Get.find<BiometricController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.home),
        actions: [
          IconButton(
            tooltip: AppStrings.logout,
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: HomeLayout(
        onRefresh: controller.loadProfile,
        primary: [
          Obx(() {
            final error = controller.error.value;
            final profile = controller.profile.value;
            if (controller.isLoading.value) {
              return const SizedBox(height: 180, child: AppLoader());
            }
            if (error != null) {
              return SizedBox(
                height: 360,
                child: ErrorView(error: error, onRetry: controller.loadProfile),
              );
            }
            return profile == null
                ? const SizedBox.shrink()
                : ProfileCard(profile: profile);
          }),
          Obx(
            () => SettingsCard(
              themeMode: theme.themeMode.value,
              onThemeModeChanged: theme.setThemeMode,
              isOffline: offline.isOffline.value,
              onOfflineChanged: (value) {
                offline.set(value);
                controller.loadProfile();
              },
              biometricAvailable: biometric.available.value,
              biometricEnabled: biometric.enabled.value,
              biometricKind: biometric.kind.value,
              onBiometricChanged: biometric.setEnabled,
            ),
          ),
        ],
        secondary: [
          const WidgetShowcaseCard(),
          AppButton(
            label: AppStrings.logout,
            icon: Icons.logout_rounded,
            variant: AppButtonVariant.secondary,
            onPressed: () => _logout(context),
          ),
        ],
      ),
    );
  }
}
