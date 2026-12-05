import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_starter/core/exceptions/app_exception.dart';
import 'package:bloc_starter/core/exceptions/error_logger.dart';

/// Logs every bloc / cubit error, and transitions in debug builds.
class AppBlocObserver extends BlocObserver {
  AppBlocObserver(this._errorLogger);

  final ErrorLogger _errorLogger;

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    if (kDebugMode) {
      debugPrint('🔁 ${bloc.runtimeType}: ${change.nextState.runtimeType}');
    }
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    if (error is AppException) {
      _errorLogger.logAppException(error);
    } else {
      _errorLogger.logError(error, stackTrace);
    }
    super.onError(bloc, error, stackTrace);
  }
}
