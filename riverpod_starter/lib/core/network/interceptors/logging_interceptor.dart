import 'package:dio/dio.dart';
import 'package:riverpod_starter/core/network/network_logger.dart';

/// Forwards Dio traffic to [NetworkLogger]. Added only when the flavor's
/// `enableLogging` is on.
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    NetworkLogger.logRequest(options);
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    NetworkLogger.logResponse(response);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    NetworkLogger.logError(err);
    handler.next(err);
  }
}
