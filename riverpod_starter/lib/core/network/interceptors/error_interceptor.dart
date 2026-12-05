import 'package:dio/dio.dart';
import 'package:riverpod_starter/core/exceptions/api_exception.dart';
import 'package:riverpod_starter/core/exceptions/network_exception.dart';

/// Attaches a typed app exception to every [DioException.error]:
/// [ApiException] when the server answered, [NetworkException] otherwise.
/// Errors that already carry one (e.g. `NoInternetException`) pass through.
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.error is Exception && err.error is! DioException) {
      return handler.next(err);
    }
    final response = err.response;
    final mapped = response != null && err.type == DioExceptionType.badResponse
        ? ApiException.fromResponse(response)
        : NetworkException.fromDioException(err);
    handler.next(err.copyWith(error: mapped));
  }
}
