import 'package:mobx/mobx.dart';
import 'package:mobx_starter/core/exceptions/error_logger.dart';

/// Sends errors thrown inside MobX reactions to [ErrorLogger].
void registerMobxErrorLogger(ErrorLogger errorLogger) {
  mainContext.onReactionError((error, reaction) {
    errorLogger.logError(error, StackTrace.current);
  });
}
