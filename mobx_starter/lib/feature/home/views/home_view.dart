import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mobx_starter/core/constants/app_messages.dart';
import 'package:mobx_starter/core/constants/app_strings.dart';
import 'package:mobx_starter/core/di/injection.dart';
import 'package:mobx_starter/core/network/offline_mode_store.dart';
import 'package:mobx_starter/core/theme/theme_store.dart';
import 'package:mobx_starter/feature/home/controllers/home_store.dart';
import 'package:mobx_starter/feature/home/repositories/repo.dart';
import 'package:mobx_starter/feature/home/views/component/home_layout.dart';
import 'package:mobx_starter/feature/home/views/component/profile_card.dart';
import 'package:mobx_starter/feature/home/views/component/settings_card.dart';
import 'package:mobx_starter/feature/home/views/component/widget_showcase_card.dart';
import 'package:mobx_starter/feature/login/controllers/auth_store.dart';
import 'package:mobx_starter/feature/login/controllers/biometric_store.dart';
import 'package:mobx_starter/shared/widgets/app_button.dart';
import 'package:mobx_starter/shared/widgets/app_dialogs.dart';
import 'package:mobx_starter/shared/widgets/app_loader.dart';
import 'package:mobx_starter/shared/widgets/state_views.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  // Page-scoped store.
  final HomeStore _store = HomeStore(
    repository: () => getIt<HomeRepository>(),
    errorLogger: getIt(),
  )..loadProfile();
  final ThemeStore _theme = getIt();
  final OfflineModeStore _offline = getIt();
  final BiometricStore _biometric = getIt();

  Future<void> _logout() async {
    final confirmed = await AppDialogs.showConfirm(
      context,
      title: AppStrings.logout,
      message: AppMessages.logoutConfirm,
      confirmLabel: AppStrings.logout,
      isDestructive: true,
    );
    if (confirmed ?? false) await getIt<AuthStore>().logout();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.home),
        actions: [
          IconButton(
            tooltip: AppStrings.logout,
            icon: const Icon(Icons.logout_rounded),
            onPressed: _logout,
          ),
        ],
      ),
      body: HomeLayout(
        onRefresh: _store.loadProfile,
        primary: [
          Observer(
            builder: (_) {
              final error = _store.error;
              final profile = _store.profile;
              if (_store.isLoading) {
                return const SizedBox(height: 180, child: AppLoader());
              }
              if (error != null) {
                return SizedBox(
                  height: 360,
                  child: ErrorView(error: error, onRetry: _store.loadProfile),
                );
              }
              return profile == null
                  ? const SizedBox.shrink()
                  : ProfileCard(profile: profile);
            },
          ),
          Observer(
            builder: (_) => SettingsCard(
              themeMode: _theme.themeMode,
              onThemeModeChanged: _theme.setThemeMode,
              isOffline: _offline.isOffline,
              onOfflineChanged: (value) {
                _offline.set(value);
                _store.loadProfile();
              },
              biometricAvailable: _biometric.available,
              biometricEnabled: _biometric.enabled,
              biometricKind: _biometric.kind,
              onBiometricChanged: _biometric.setEnabled,
            ),
          ),
        ],
        secondary: [
          const WidgetShowcaseCard(),
          AppButton(
            label: AppStrings.logout,
            icon: Icons.logout_rounded,
            variant: AppButtonVariant.secondary,
            onPressed: _logout,
          ),
        ],
      ),
    );
  }
}
