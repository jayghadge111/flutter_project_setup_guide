import 'package:riverpod_starter/core/constants/app_messages.dart';

/// Reusable `TextFormField` validators.
class Validators {
  Validators._();

  static String? required(String? value) =>
      (value == null || value.trim().isEmpty)
      ? AppMessages.requiredField
      : null;

  static String? email(String? value) {
    final error = required(value);
    if (error != null) return error;
    final regex = RegExp(r'^[\w\-.+]+@([\w-]+\.)+[\w-]{2,}$');
    return regex.hasMatch(value!.trim()) ? null : AppMessages.invalidEmail;
  }

  static String? Function(String?) minLength(int length) => (value) {
    final error = required(value);
    if (error != null) return error;
    return value!.length < length ? AppMessages.minLength(length) : null;
  };
}
