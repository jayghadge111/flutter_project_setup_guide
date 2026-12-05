/// Where the session stands. Drives the router's redirects.
enum AuthStatus {
  /// Startup checks still running — show the splash.
  unknown,

  authenticated,
  unauthenticated,

  /// A session exists but biometric unlock is required first.
  locked,

  /// Rooted / jailbroken device on a build that forbids it.
  compromised,
}
