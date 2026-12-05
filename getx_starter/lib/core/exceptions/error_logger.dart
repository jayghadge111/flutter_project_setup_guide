import 'package:getx_starter/core/exceptions/app_exception.dart';
import 'package:flutter/foundation.dart';

class ErrorLogger {
  void logError(Object error, StackTrace? stackTrace) {
    // * This can be replaced with a call to a crash reporting tool of choice
    // Sentry.captureException(error, stackTrace: stackTrace);
    debugPrint('$error, $stackTrace');
  }

  void logAppException(AppException exception) {
    // * This can be replaced with a call to a crash reporting tool of choice
    // Sentry.captureException(exception, stackTrace: StackTrace.current);
    debugPrint('$exception');
  }
}
