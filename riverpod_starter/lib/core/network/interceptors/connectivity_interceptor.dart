import 'package:dio/dio.dart';
import 'package:riverpod_starter/core/config/security_config.dart';
import 'package:riverpod_starter/core/connectivity/connectivity_service.dart';
import 'package:riverpod_starter/core/exceptions/no_internet_exception.dart';
import 'package:riverpod_starter/core/exceptions/vpn_detected_exception.dart';

/// Fails fast before a request leaves the device when there is no internet,
/// or when a VPN is active and the flavor blocks VPN traffic.
class ConnectivityInterceptor extends Interceptor {
  ConnectivityInterceptor(this._connectivity);

  final ConnectivityService _connectivity;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final status = await _connectivity.check();

    if (!status.hasInternet) {
      return handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          error: NoInternetException(),
        ),
      );
    }

    if (status.isVpnActive && SecurityConfig.blockOnVpn) {
      return handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.unknown,
          error: VpnDetectedException(),
        ),
      );
    }

    handler.next(options);
  }
}
