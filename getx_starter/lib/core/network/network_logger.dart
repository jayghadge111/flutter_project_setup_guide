import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Pretty request / response logging. Debug builds only, and secrets
/// (`Authorization`, passwords, tokens) are redacted.
class NetworkLogger {
  NetworkLogger._();

  static const _redacted = '***';
  static const _sensitiveKeys = {
    'authorization',
    'password',
    'accesstoken',
    'refreshtoken',
    'access_token',
    'refresh_token',
    'token',
  };

  static void logRequest(RequestOptions options) {
    if (!kDebugMode) return;
    debugPrint('┌── REQUEST ─────────────────────────────');
    debugPrint('│ ${options.method} ${options.uri}');
    debugPrint('│ Headers: ${_redact(options.headers)}');
    if (options.data != null) debugPrint('│ Body: ${_pretty(options.data)}');
    debugPrint('└────────────────────────────────────────');
  }

  static void logResponse(Response<dynamic> response) {
    if (!kDebugMode) return;
    debugPrint('┌── RESPONSE ────────────────────────────');
    debugPrint(
      '│ ${response.statusCode} ${response.requestOptions.method} '
      '${response.requestOptions.uri}',
    );
    debugPrint('│ Body: ${_pretty(response.data)}');
    debugPrint('└────────────────────────────────────────');
  }

  static void logError(Object error, [StackTrace? stackTrace]) {
    if (!kDebugMode) return;
    debugPrint('┌── NETWORK ERROR ───────────────────────');
    if (error is DioException) {
      debugPrint(
        '│ ${error.requestOptions.method} ${error.requestOptions.uri}',
      );
      debugPrint('│ Type: ${error.type.name}');
      if (error.response != null) {
        debugPrint('│ Status: ${error.response?.statusCode}');
        debugPrint('│ Body: ${_pretty(error.response?.data)}');
      }
      debugPrint('│ Error: ${error.error ?? error.message}');
    } else {
      debugPrint('│ Error: $error');
    }
    if (stackTrace != null) debugPrint('│ StackTrace: $stackTrace');
    debugPrint('└────────────────────────────────────────');
  }

  static dynamic _redact(dynamic value) {
    if (value is Map) {
      return value.map(
        (key, v) => MapEntry(
          key,
          _sensitiveKeys.contains(key.toString().toLowerCase())
              ? _redacted
              : _redact(v),
        ),
      );
    }
    if (value is List) return value.map(_redact).toList();
    return value;
  }

  static String _pretty(dynamic data) {
    try {
      final decoded = data is String ? jsonDecode(data) : data;
      final text = const JsonEncoder.withIndent('  ').convert(_redact(decoded));
      return text.length > 2000 ? '${text.substring(0, 2000)}…' : text;
    } catch (_) {
      return data.toString();
    }
  }
}
