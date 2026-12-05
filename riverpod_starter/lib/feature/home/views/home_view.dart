import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_starter/core/constants/app_messages.dart';
import 'package:riverpod_starter/core/constants/app_strings.dart';
import 'package:riverpod_starter/core/providers/core_providers.dart';
import 'package:riverpod_starter/core/theme/theme_mode_controller.dart';
import 'package:riverpod_starter/feature/home/controllers/home_controller.dart';
import 'package:riverpod_starter/feature/home/views/component/home_layout.dart';
import 'package:riverpod_starter/feature/home/views/component/profile_card.dart';
import 'package:riverpod_starter/feature/home/views/component/settings_card.dart';
import 'package:riverpod_starter/feature/home/views/component/widget_showcase_card.dart';
import 'package:riverpod_starter/feature/login/controllers/auth_controller.dart';
import 'package:riverpod_starter/feature/login/controllers/biometric_controller.dart';
import 'package:riverpod_starter/shared/widgets/app_button.dart';
import 'package:riverpod_starter/shared/widgets/app_dialogs.dart';
import 'package:riverpod_starter/shared/widgets/app_loader.dart';
import 'package:riverpod_starter/shared/widgets/state_views.dart';

class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final confirmed = await AppDialogs.showConfirm(
      context,
      title: AppStrings.logout,
      message: AppMessages.logoutConfirm,
      confirmLabel: AppStrings.logout,
      isDestructive: true,
    );
    if (confirmed ?? false) {
      await ref.read(authControllerProvider.notifier).logout();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final biometric = ref.watch(biometricControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.home),
        actions: [
          IconButton(
            tooltip: AppStrings.logout,
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => _logout(context, ref),
          ),
        ],
      ),
      body: HomeLayout(
        onRefresh: () => ref.refresh(profileProvider.future),
        primary: [
          profile.when(
            data: (data) => ProfileCard(profile: data),
            loading: () => const SizedBox(height: 180, child: AppLoader()),
            error: (error, _) => SizedBox(
              height: 360,
              child: ErrorView(
                error: error,
                onRetry: () => ref.invalidate(profileProvider),
              ),
            ),
          ),
          SettingsCard(
            themeMode: ref.watch(themeModeProvider),
            onThemeModeChanged: (mode) =>
                ref.read(themeModeProvider.notifier).setThemeMode(mode),
            isOffline: ref.watch(offlineModeStateProvider),
            onOfflineChanged: (value) =>
                ref.read(offlineModeStateProvider.notifier).set(value),
            biometricAvailable: biometric.available,
            biometricEnabled: biometric.enabled,
            biometricKind: biometric.kind,
            onBiometricChanged: (value) => ref
                .read(biometricControllerProvider.notifier)
                .setEnabled(value),
          ),
        ],
        secondary: [
          const WidgetShowcaseCard(),
          AppButton(
            label: AppStrings.logout,
            icon: Icons.logout_rounded,
            variant: AppButtonVariant.secondary,
            onPressed: () => _logout(context, ref),
          ),
        ],
      ),
    );
  }
}
