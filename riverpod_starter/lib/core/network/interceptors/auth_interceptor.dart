import 'package:dio/dio.dart';
import 'package:riverpod_starter/core/config/app_config.dart';
import 'package:riverpod_starter/core/constants/api_endpoints.dart';
import 'package:riverpod_starter/core/constants/app_constants.dart';
import 'package:riverpod_starter/core/storage/session_storage.dart';

/// Adds common headers and the bearer token, and on a `401` refreshes the
/// token once and retries the original request.
///
/// Pass `Options(extra: {AuthInterceptor.skipAuth: true})` for calls that
/// must not carry a token (login, refresh).
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required this._dio,
    required this._storage,
    required this._onSessionExpired,
  });

  static const String skipAuth = 'skipAuth';
  static const String _retried = 'retried';

  final Dio _dio;
  final SessionStorage _storage;
  final void Function() _onSessionExpired;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.headers.addAll({
      'Accept': 'application/json',
      'X-Api-Client': AppConfig.instance.apiClient,
    });

    if (options.extra[skipAuth] != true) {
      final token = await _storage.readAccessToken();
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final isUnauthorized = err.response?.statusCode == 401;
    final canRetry =
        options.extra[skipAuth] != true && options.extra[_retried] != true;

    if (!isUnauthorized || !canRetry) return handler.next(err);

    final refreshed = await _refreshToken();
    if (!refreshed) {
      await _storage.clearSession();
      _onSessionExpired();
      return handler.next(err);
    }

    try {
      options.extra[_retried] = true;
      final token = await _storage.readAccessToken();
      options.headers['Authorization'] = 'Bearer $token';
      final response = await _dio.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  /// Uses a bare [Dio] so the refresh call does not loop through this
  /// interceptor. Being a [QueuedInterceptor], concurrent 401s wait here and
  /// reuse the new token instead of refreshing several times.
  Future<bool> _refreshToken() async {
    final refreshToken = await _storage.readRefreshToken();
    if (refreshToken == null) return false;
    try {
      final config = AppConfig.instance;
      final response =
          await Dio(
            BaseOptions(
              baseUrl: config.baseUrl,
              connectTimeout: config.connectTimeout,
              receiveTimeout: config.receiveTimeout,
            ),
          ).post<Map<String, dynamic>>(
            ApiEndpoints.refreshToken,
            data: {
              'refreshToken': refreshToken,
              'expiresInMins': AppConstants.tokenExpiryMins,
            },
          );
      final data = response.data;
      final accessToken = data?['accessToken'] as String?;
      if (accessToken == null) return false;
      await _storage.saveTokens(
        accessToken: accessToken,
        refreshToken: data?['refreshToken'] as String? ?? refreshToken,
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
