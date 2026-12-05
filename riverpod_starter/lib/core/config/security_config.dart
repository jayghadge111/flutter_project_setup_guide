import 'package:riverpod_starter/core/config/app_config.dart';

/// Security switches. Most follow the flavor so DEV stays easy to debug and
/// PROD stays locked down — flip them here if your project needs otherwise.
class SecurityConfig {
  SecurityConfig._();

  /// Block rooted / jailbroken devices.
  static bool get isRootDetectionRequired => AppConfig.instance.isProduction;

  /// Logs the user out after this long without a touch.
  static const Duration inactivityTimeout = Duration(minutes: 5);

  /// Reject API calls while a VPN is active (per flavor, from `.env`).
  static bool get blockOnVpn => AppConfig.instance.blockOnVpn;

  /// Endpoint security events would be pushed to (SIEM). Empty = log only.
  static const String siemEndpoint = '';
}
