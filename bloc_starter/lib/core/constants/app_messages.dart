/// User-facing messages. Keep copy here so it can be localized later.
class AppMessages {
  AppMessages._();

  // ---- Generic ----
  static const String somethingWentWrong =
      'Something went wrong. Please try again.';
  static const String emptyResponse = 'The server returned an empty response.';
  static const String unexpectedFormat =
      'We received data in an unexpected format.';

  // ---- Network ----
  static const String noInternet = 'No internet connection, please try again.';
  static const String noInternetTitle = 'You are offline';
  static const String backOnline = 'Back online';
  static const String vpnDetected =
      'A VPN connection was detected. Please disconnect it and try again.';
  static const String vpnDetectedTitle = 'VPN detected';
  static const String timeout = 'The request timed out. Please try again.';
  static const String requestCancelled = 'The request was cancelled.';
  static const String badCertificate =
      'Secure connection failed. Please check your network.';

  // ---- Auth ----
  static const String loginSuccess = 'Welcome back!';
  static const String loginFailedTitle = 'Login failed';
  static const String logoutSuccess = 'You have been logged out.';
  static const String logoutConfirm = 'Are you sure you want to log out?';
  static const String sessionExpired =
      'Your session has expired. Please log in again.';
  static const String inactivityLogout = 'Logged out due to inactivity.';
  static const String invalidCredentials = 'Invalid username or password.';

  // ---- Security ----
  static const String deviceCompromisedTitle = 'Device not supported';
  static const String deviceCompromised =
      'This device appears to be rooted or jailbroken. For your security the '
      'app cannot run on it.';

  // ---- Biometrics ----
  static const String biometricReason = 'Unlock to continue';
  static const String biometricEnableReason =
      'Confirm to enable biometric unlock';
  static const String biometricUnavailable =
      'Biometric authentication is not available on this device.';
  static const String biometricNotEnrolled =
      'No biometrics enrolled. Set up Face ID or fingerprint in Settings.';
  static const String biometricLockedOut =
      'Too many attempts. Biometrics are temporarily locked.';
  static const String biometricFailed = 'Biometric authentication failed.';
  static const String biometricEnabled = 'Biometric unlock enabled';
  static const String biometricDisabled = 'Biometric unlock disabled';

  // ---- Validation ----
  static const String requiredField = 'This field is required';
  static const String invalidEmail = 'Enter a valid email address';
  static String minLength(int length) => 'Must be at least $length characters';
}
