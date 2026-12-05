import 'package:dio/dio.dart';
import 'package:riverpod_starter/core/constants/app_messages.dart';

/// The request never got a usable answer: timeout, DNS/socket failure,
/// TLS error or cancellation. [statusCode] is `-1` when there was no
/// response at all.
class NetworkException implements Exception {
  final int statusCode;
  final String message;
  final String? responseBody;

  NetworkException({
    required this.statusCode,
    required this.message,
    this.responseBody,
  });

  factory NetworkException.fromResponse(Response<dynamic> response) {
    final statusCode = response.statusCode ?? -1;
    return NetworkException(
      statusCode: statusCode,
      message: _getMessageForStatusCode(statusCode),
      responseBody: response.data?.toString(),
    );
  }

  factory NetworkException.fromDioException(DioException exception) {
    final message = switch (exception.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => AppMessages.timeout,
      DioExceptionType.cancel => AppMessages.requestCancelled,
      DioExceptionType.badCertificate => AppMessages.badCertificate,
      DioExceptionType.connectionError => AppMessages.noInternet,
      _ => AppMessages.somethingWentWrong,
    };
    return NetworkException(
      statusCode: exception.response?.statusCode ?? -1,
      message: message,
      responseBody: exception.response?.data?.toString(),
    );
  }

  static String _getMessageForStatusCode(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'Bad Request';
      case 401:
        return 'Unauthorized';
      case 403:
        return 'Forbidden';
      case 404:
        return 'Not Found';
      case 500:
        return 'Internal Server Error';
      case 502:
        return 'Bad Gateway';
      case 503:
        return 'Service Unavailable';
      default:
        return 'Network Error ($statusCode)';
    }
  }

  @override
  String toString() => 'NetworkException: $statusCode $message';
}
