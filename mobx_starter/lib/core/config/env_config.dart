/// Contract every flavor (DEV / QA / PROD / OFFLINE) implements.
///
/// Add a new value here, then implement it in each `*_config.dart`.
abstract class EnvConfig {
  /// Short display name, e.g. `DEV`.
  String get name;

  /// Value sent in the `X-Api-Client` header.
  String get apiClient;

  String get baseUrl;

  Duration get connectTimeout;

  Duration get receiveTimeout;

  /// Prints requests/responses (debug builds only, secrets redacted).
  bool get enableLogging;

  /// Rejects API calls while a VPN connection is detected.
  bool get blockOnVpn;

  bool get isProduction => false;

  /// Uses the offline (mock) repositories instead of the network.
  bool get isOffline => false;

  /// Reads every required value so a bad `.env` fails at startup, not
  /// halfway through a user flow.
  void validate() {
    name;
    apiClient;
    baseUrl;
  }
}
