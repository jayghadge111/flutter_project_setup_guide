import 'package:riverpod_starter/core/config/app_config.dart';

/// Feature flags. Toggle behaviour here instead of scattering `if`s.
class AppFeatures {
  AppFeatures._();

  /// Portrait-only on phones (shortest side < 600dp). Tablets, unfolded
  /// foldables and the iPhone Duo inner screen may rotate freely; the rule is
  /// re-applied whenever the window changes (fold / unfold, split screen).
  static const bool lockPortraitOnPhones = true;

  /// Offer biometric unlock (Face ID / Touch ID / fingerprint).
  static const bool enableBiometricLogin = true;

  /// Blocks screenshots / blurs the app switcher.
  static bool get isScreenProtectionRequired => AppConfig.instance.isProduction;

  /// Logs out after `SecurityConfig.inactivityTimeout`.
  static const bool enableInactivityLogout = true;

  /// Detects VPN connections and shows a banner. Whether API calls are
  /// blocked is a separate, per-flavor switch: `*_BLOCK_ON_VPN` in `.env`.
  static const bool enableVpnDetection = true;

  /// Shows the corner banner with the flavor name (DEV / QA / OFFLINE).
  static bool get showEnvironmentBanner => !AppConfig.instance.isProduction;

  /// Lets testers switch to the offline repositories at runtime.
  static bool get allowOfflineToggle => !AppConfig.instance.isProduction;
}
