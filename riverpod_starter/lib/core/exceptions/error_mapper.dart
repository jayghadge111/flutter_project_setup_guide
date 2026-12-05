import 'dart:io';

import 'package:dio/dio.dart';
import 'package:riverpod_starter/core/constants/app_messages.dart';
import 'package:riverpod_starter/core/exceptions/api_exception.dart';
import 'package:riverpod_starter/core/exceptions/app_exception.dart';
import 'package:riverpod_starter/core/exceptions/network_exception.dart';
import 'package:riverpod_starter/core/exceptions/no_internet_exception.dart';
import 'package:riverpod_starter/core/exceptions/vpn_detected_exception.dart';

/// Turns any thrown object into something the UI can show.
class ErrorMapper {
  ErrorMapper._();

  /// Repositories call this in `on DioException catch (e)` so callers see
  /// the typed error that `ErrorInterceptor` attached, not Dio internals.
  static Object unwrap(DioException exception) =>
      exception.error ?? NetworkException.fromDioException(exception);

  /// A short, user-facing message for [error].
  static String message(Object error) {
    final e = error is DioException ? unwrap(error) : error;
    return switch (e) {
      ApiException(:final message) => message,
      NetworkException(:final message) => message,
      NoInternetException(:final message) => message,
      VpnDetectedException(:final message) => message,
      AppException(:final message) => message,
      SocketException() => AppMessages.noInternet,
      FormatException() || TypeError() => AppMessages.unexpectedFormat,
      _ => AppMessages.somethingWentWrong,
    };
  }

  /// A title for an error dialog.
  static String title(Object error) {
    final e = error is DioException ? unwrap(error) : error;
    return switch (e) {
      NoInternetException() || SocketException() => AppMessages.noInternetTitle,
      VpnDetectedException() => AppMessages.vpnDetectedTitle,
      _ => 'Something went wrong',
    };
  }

  static bool isConnectivityError(Object error) {
    final e = error is DioException ? unwrap(error) : error;
    return e is NoInternetException || e is SocketException;
  }
}
