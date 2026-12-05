/// Base for errors the app raises itself, with a code and a user-facing
/// message.
class AppException implements Exception {
  final int code;
  final String message;

  AppException({required this.code, required this.message});

  @override
  String toString() => '$code: $message';
}
