/// App-wide constant values that are not user-facing copy.
class AppConstants {
  AppConstants._();

  /// Demo account. Works against https://dummyjson.com (online) and the
  /// offline repositories. Shown on the login screen outside production.
  static const String demoUsername = 'emilys';
  static const String demoPassword = 'emilyspass';

  /// Lifetime requested for access tokens, in minutes.
  static const int tokenExpiryMins = 30;

  /// Host resolved to confirm there is real internet access, not just a
  /// connected Wi-Fi without a route out.
  static const String reachabilityHost = 'one.one.one.one';
  static const Duration reachabilityTimeout = Duration(seconds: 3);

  /// Fake latency for offline repositories so loaders are visible.
  static const Duration offlineLatency = Duration(milliseconds: 800);

  static const int minPasswordLength = 6;
}
