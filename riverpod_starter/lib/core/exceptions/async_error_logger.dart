import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_starter/core/exceptions/app_exception.dart';
import 'package:riverpod_starter/core/exceptions/error_logger.dart';

/// Logs every provider that fails or emits an [AsyncError].
// Must be base/final/sealed because ProviderObserver is base
base class AsyncErrorLogger extends ProviderObserver {
  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) {
    if (newValue case final AsyncError<Object?> err) {
      _log(context, err.error, err.stackTrace);
    }
  }

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) => _log(context, error, stackTrace);

  void _log(ProviderObserverContext context, Object error, StackTrace stack) {
    final errorLogger = context.container.read(errorLoggerProvider);
    if (error is AppException) {
      errorLogger.logAppException(error);
    } else {
      errorLogger.logError(error, stack);
    }
  }
}
