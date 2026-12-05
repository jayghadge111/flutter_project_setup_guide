import 'package:dio/dio.dart';
import 'package:riverpod_starter/core/config/app_config.dart';
import 'package:riverpod_starter/core/connectivity/connectivity_service.dart';
import 'package:riverpod_starter/core/network/interceptors/auth_interceptor.dart';
import 'package:riverpod_starter/core/network/interceptors/connectivity_interceptor.dart';
import 'package:riverpod_starter/core/network/interceptors/error_interceptor.dart';
import 'package:riverpod_starter/core/network/interceptors/logging_interceptor.dart';
import 'package:riverpod_starter/core/storage/session_storage.dart';

/// Builds the app's single [Dio] instance.
///
/// Interceptor order matters:
/// 1. [ConnectivityInterceptor] — fail fast when offline / on a blocked VPN
/// 2. [AuthInterceptor]         — headers, bearer token, 401 refresh + retry
/// 3. [LoggingInterceptor]      — sees the final request (flavor-gated)
/// 4. [ErrorInterceptor]        — converts failures into typed exceptions
class DioClient {
  DioClient._();

  static Dio create({
    required SessionStorage storage,
    required ConnectivityService connectivity,
    required void Function() onSessionExpired,
  }) {
    final config = AppConfig.instance;
    final dio = Dio(
      BaseOptions(
        baseUrl: config.baseUrl,
        connectTimeout: config.connectTimeout,
        receiveTimeout: config.receiveTimeout,
        sendTimeout: config.connectTimeout,
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
      ),
    );

    dio.interceptors.addAll([
      ConnectivityInterceptor(connectivity),
      AuthInterceptor(
        dio: dio,
        storage: storage,
        onSessionExpired: onSessionExpired,
      ),
      if (config.enableLogging) LoggingInterceptor(),
      ErrorInterceptor(),
    ]);
    return dio;
  }
}
