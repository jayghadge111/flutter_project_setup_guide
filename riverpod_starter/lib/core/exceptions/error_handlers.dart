import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:riverpod_starter/core/exceptions/error_logger.dart';
import 'package:riverpod_starter/shared/widgets/custom_error_widget.dart';

/// Routes every uncaught error to [errorLogger] and replaces the red error
/// screen with [CustomErrorWidget].
void registerErrorHandlers(ErrorLogger errorLogger) {
  // * Errors thrown by the Flutter framework
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    errorLogger.logError(details.exception, details.stack);
  };

  // * Errors from the underlying platform / OS and uncaught async errors
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    errorLogger.logError(error, stack);
    return true;
  };

  // * Shown when any widget fails to build
  ErrorWidget.builder = (FlutterErrorDetails details) =>
      CustomErrorWidget(errorDetails: details);
}
