import 'package:flutter/material.dart';
import 'package:riverpod_starter/core/theme/app_colors.dart';

/// Snackbars from anywhere (controllers, interceptors) without a context.
/// Wire [scaffoldMessengerKey] into `MaterialApp.scaffoldMessengerKey`.
class GlobalSnackbar {
  GlobalSnackbar._();

  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static void showSuccess(String message) =>
      _show(message, Icons.check_circle_rounded, (c) => c.success);

  static void showError(String message) =>
      _show(message, Icons.error_rounded, (c) => c.danger);

  static void showWarning(String message) =>
      _show(message, Icons.warning_rounded, (c) => c.warning);

  static void showInfo(String message) =>
      _show(message, Icons.info_rounded, (c) => c.info);

  static void _show(
    String message,
    IconData icon,
    Color Function(AppSemanticColors) pickColor,
  ) {
    final messenger = scaffoldMessengerKey.currentState;
    final context = scaffoldMessengerKey.currentContext;
    if (messenger == null || context == null) return;
    final color = pickColor(context.semanticColors);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: color,
          content: Row(
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
  }
}
