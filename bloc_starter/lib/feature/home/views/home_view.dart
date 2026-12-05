import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_starter/core/constants/app_messages.dart';
import 'package:bloc_starter/core/constants/app_strings.dart';
import 'package:bloc_starter/core/di/injection.dart';
import 'package:bloc_starter/core/network/offline_mode_cubit.dart';
import 'package:bloc_starter/core/theme/theme_cubit.dart';
import 'package:bloc_starter/feature/home/controllers/home_cubit.dart';
import 'package:bloc_starter/feature/home/controllers/home_state.dart';
import 'package:bloc_starter/feature/home/repositories/repo.dart';
import 'package:bloc_starter/feature/home/views/component/home_layout.dart';
import 'package:bloc_starter/feature/home/views/component/profile_card.dart';
import 'package:bloc_starter/feature/home/views/component/settings_card.dart';
import 'package:bloc_starter/feature/home/views/component/widget_showcase_card.dart';
import 'package:bloc_starter/feature/login/controllers/auth_cubit.dart';
import 'package:bloc_starter/feature/login/controllers/biometric_cubit.dart';
import 'package:bloc_starter/shared/widgets/app_button.dart';
import 'package:bloc_starter/shared/widgets/app_dialogs.dart';
import 'package:bloc_starter/shared/widgets/app_loader.dart';
import 'package:bloc_starter/shared/widgets/state_views.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          HomeCubit(repository: () => getIt<HomeRepository>())..loadProfile(),
      child: const _HomeBody(),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody();

  Future<void> _logout(BuildContext context) async {
    final confirmed = await AppDialogs.showConfirm(
      context,
      title: AppStrings.logout,
      message: AppMessages.logoutConfirm,
      confirmLabel: AppStrings.logout,
      isDestructive: true,
    );
    if ((confirmed ?? false) && context.mounted) {
      await context.read<AuthCubit>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final homeCubit = context.read<HomeCubit>();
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
        onRefresh: homeCubit.loadProfile,
        primary: [
          BlocBuilder<HomeCubit, HomeState>(
            builder: (context, state) => switch (state) {
              HomeLoading() => const SizedBox(height: 180, child: AppLoader()),
              HomeLoaded(:final profile) => ProfileCard(profile: profile),
              HomeError(:final error) => SizedBox(
                height: 360,
                child: ErrorView(error: error, onRetry: homeCubit.loadProfile),
              ),
            },
          ),
          Builder(
            builder: (context) {
              final biometric = context.watch<BiometricCubit>().state;
              return SettingsCard(
                themeMode: context.watch<ThemeCubit>().state,
                onThemeModeChanged: context.read<ThemeCubit>().setThemeMode,
                isOffline: context.watch<OfflineModeCubit>().state,
                onOfflineChanged: (value) {
                  context.read<OfflineModeCubit>().set(value);
                  homeCubit.loadProfile();
                },
                biometricAvailable: biometric.available,
                biometricEnabled: biometric.enabled,
                biometricKind: biometric.kind,
                onBiometricChanged: context.read<BiometricCubit>().setEnabled,
              );
            },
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
