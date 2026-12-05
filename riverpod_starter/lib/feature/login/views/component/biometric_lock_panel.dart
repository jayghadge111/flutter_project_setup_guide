import 'package:flutter/material.dart';
import 'package:riverpod_starter/core/constants/app_strings.dart';
import 'package:riverpod_starter/core/security/biometric_service.dart';
import 'package:riverpod_starter/shared/widgets/adaptive/constrained_content.dart';
import 'package:riverpod_starter/shared/widgets/app_button.dart';

/// Lock screen body. Pure UI — the view supplies state and callbacks.
/// [DisplayFeatureSubScreen] keeps it off the hinge on dual-screen devices.
class BiometricLockPanel extends StatelessWidget {
  const BiometricLockPanel({
    super.key,
    required this.kind,
    required this.isBusy,
    required this.onUnlock,
    required this.onUsePassword,
  });

  final BiometricKind kind;
  final bool isBusy;
  final VoidCallback onUnlock;
  final VoidCallback onUsePassword;

  static IconData iconFor(BiometricKind kind) => switch (kind) {
    BiometricKind.face => Icons.face_retouching_natural_rounded,
    BiometricKind.fingerprint => Icons.fingerprint_rounded,
    BiometricKind.iris => Icons.remove_red_eye_outlined,
    _ => Icons.lock_outline_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: DisplayFeatureSubScreen(
        child: SafeArea(
          child: ConstrainedContent(
            maxWidth: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    iconFor(kind),
                    size: 64,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  AppStrings.lockTitle,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.lockSubtitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 32),
                AppButton(
                  label: AppStrings.unlock,
                  icon: iconFor(kind),
                  isLoading: isBusy,
                  onPressed: onUnlock,
                ),
                const SizedBox(height: 8),
                AppButton(
                  label: AppStrings.usePassword,
                  variant: AppButtonVariant.text,
                  onPressed: isBusy ? null : onUsePassword,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
