import 'package:flutter/material.dart';
import 'package:riverpod_starter/core/config/app_config.dart';
import 'package:riverpod_starter/core/constants/app_features.dart';
import 'package:riverpod_starter/core/constants/app_strings.dart';
import 'package:riverpod_starter/core/security/biometric_service.dart';
import 'package:riverpod_starter/feature/login/views/component/biometric_lock_panel.dart';

/// Theme picker, offline toggle and environment info. Pure UI — the view
/// passes current values and callbacks.
class SettingsCard extends StatelessWidget {
  const SettingsCard({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.isOffline,
    required this.onOfflineChanged,
    this.biometricAvailable = false,
    this.biometricEnabled = false,
    this.biometricKind = BiometricKind.none,
    this.onBiometricChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final bool isOffline;
  final ValueChanged<bool> onOfflineChanged;
  final bool biometricAvailable;
  final bool biometricEnabled;
  final BiometricKind biometricKind;
  final ValueChanged<bool>? onBiometricChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.appearance, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            // Narrow panes (a half of a foldable) drop the icons so the
            // labels never wrap.
            LayoutBuilder(
              builder: (context, constraints) {
                final showIcons = constraints.maxWidth >= 340;
                Widget? icon(IconData data) => showIcons ? Icon(data) : null;
                return SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    showSelectedIcon: showIcons,
                    segments: [
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: icon(Icons.light_mode_outlined),
                        label: const Text('Light', maxLines: 1),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: icon(Icons.dark_mode_outlined),
                        label: const Text('Dark', maxLines: 1),
                      ),
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: icon(Icons.brightness_auto_outlined),
                        label: const Text('System', maxLines: 1),
                      ),
                    ],
                    selected: {themeMode},
                    onSelectionChanged: (s) => onThemeModeChanged(s.first),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            if (biometricAvailable)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: Icon(BiometricLockPanel.iconFor(biometricKind)),
                title: const Text(AppStrings.biometricUnlock),
                subtitle: const Text(AppStrings.biometricUnlockHint),
                value: biometricEnabled,
                onChanged: onBiometricChanged,
              ),
            if (AppFeatures.allowOfflineToggle)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(AppStrings.offlineMode),
                subtitle: const Text(AppStrings.offlineModeHint),
                value: isOffline,
                onChanged: onOfflineChanged,
              ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.dns_outlined),
              title: const Text(AppStrings.environment),
              subtitle: Text(AppConfig.instance.baseUrl),
              trailing: Chip(label: Text(AppConfig.instance.name)),
            ),
          ],
        ),
      ),
    );
  }
}
